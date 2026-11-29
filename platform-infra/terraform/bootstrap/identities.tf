# GitHub immutable OIDC subject prefix: repo:<owner>@<owner_id>/<repo>@<repo_id>
locals {
  github_sub_prefix = "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repository}@${var.github_repository_id}"
}

resource "google_service_account" "terraform_plan" {
  project      = var.project_id
  account_id   = var.plan_service_account_id
  display_name = "Kaveri Terraform Plan (read-only)"
  description  = "Federated read-only identity for PR terraform plan."
  depends_on   = [google_project_service.identity_apis]
}

resource "google_service_account" "terraform_deployer" {
  project      = var.project_id
  account_id   = var.deployer_service_account_id
  display_name = "Kaveri Terraform Deployer"
  description  = "Federated identity for approved terraform apply."
  depends_on   = [google_project_service.identity_apis]
}

# Any workflow run in the platform repo (matched by immutable repository ID) may use the plan identity.
resource "google_service_account_iam_member" "plan_wif" {
  service_account_id = google_service_account.terraform_plan.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository_id/${var.github_repository_id}"
}

# Only jobs running in an approved GitHub environment may use the deployer.
resource "google_service_account_iam_member" "deployer_wif" {
  for_each = toset(var.github_deploy_environments)

  service_account_id = google_service_account.terraform_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/subject/${local.github_sub_prefix}:environment:${each.value}"
}

# CI image pusher for kaveri-boutique: no project roles; writer on one Artifact Registry repository (#72).
resource "google_service_account" "ci_image_pusher" {
  project      = var.project_id
  account_id   = var.image_pusher_service_account_id
  display_name = "KAVERI CI image pusher (kaveri-boutique)"
  description  = "Pushes images to kaveri-dev-docker from kaveri-boutique main only. No other roles."
}

resource "google_service_account_iam_member" "ci_image_pusher_wif" {
  service_account_id = google_service_account.ci_image_pusher.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository_id/${var.boutique_repository_id}"
}

# Platform add-ons identity (ADR-0016 addendum, P2-25): installs in-cluster platform software (Argo CD)
# through platform-addons-dev only. Separate from the Terraform deployer (separation of duties).
resource "google_service_account" "platform_addons" {
  project      = var.project_id
  account_id   = "kaveri-platform-addons"
  display_name = "KAVERI platform add-ons (in-cluster installs)"
  description  = "Used only by platform-addons-dev in environment dev to install in-cluster platform software."
  depends_on   = [google_project_service.identity_apis]
}

# Same trust pattern as the deployer: only jobs in the approved dev environment of kaveri-platform.
resource "google_service_account_iam_member" "platform_addons_wif" {
  service_account_id = google_service_account.platform_addons.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/subject/${local.github_sub_prefix}:environment:dev"
}

# In-cluster object rights (Secrets, CRDs, RBAC) that Helm needs; the Terraform deployer keeps clusterAdmin only.
resource "google_project_iam_member" "platform_addons_container_admin" {
  project = var.project_id
  role    = "roles/container.admin"
  member  = "serviceAccount:${google_service_account.platform_addons.email}"
}
