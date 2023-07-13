# Service Accounts
## Node
resource "google_service_account" "gitlab_gke_node_service_account" {
  count = min(local.total_node_pool_count, 1)

  # Ensure account ID is 30 characters or less by trimming and only using alnum characters
  account_id   = "${var.service_account_prefix}-gke-node"
  display_name = "${var.prefix}-gke-node"
}

## Workload Identity Roles
resource "google_service_account" "gitlab_gke_webservice_service_account" {
  count = min(var.webservice_node_pool_count + var.webservice_node_pool_max_count, 1)

  # Ensure account ID is 30 characters or less by trimming and only using alnum characters
  account_id   = "${var.service_account_prefix}-gke-webservice"
  display_name = "${var.prefix}-gke-webservice"
}
resource "google_service_account" "gitlab_gke_sidekiq_service_account" {
  count = min(var.sidekiq_node_pool_count + var.sidekiq_node_pool_max_count, 1)

  # Ensure account ID is 30 characters or less by trimming and only using alnum characters
  account_id   = "${var.service_account_prefix}-gke-sidekiq"
  display_name = "${var.prefix}-gke-sidekiq"
}
resource "google_service_account" "gitlab_gke_toolbox_service_account" {
  count = min(var.supporting_node_pool_count + var.supporting_node_pool_max_count, 1)

  # Ensure account ID is 30 characters or less by trimming and only using alnum characters
  account_id   = "${var.service_account_prefix}-gke-toolbox"
  display_name = "${var.prefix}-gke-toolbox"
}
resource "google_service_account" "gitlab_gke_registry_service_account" {
  count = var.supporting_node_pool_count + var.supporting_node_pool_max_count > 0 && local.gitlab_gcs_registry_policy_create ? 1 : 0

  # Ensure account ID is 30 characters or less by trimming and only using alnum characters
  account_id   = "${var.service_account_prefix}-gke-registry"
  display_name = "${var.prefix}-gke-registry"
}

## Service Account Workload Identity role
resource "google_service_account_iam_member" "gitlab_gke_webservice_service_account_workload_identity_role" {
  count = min(var.webservice_node_pool_count + var.webservice_node_pool_max_count, 1)

  service_account_id = google_service_account.gitlab_gke_webservice_service_account[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project}.svc.id.goog[${var.gke_gitlab_charts_namespace}/gitlab-webservice]"
}
resource "google_service_account_iam_member" "gitlab_gke_sidekiq_service_account_workload_identity_role" {
  count = min(var.sidekiq_node_pool_count + var.sidekiq_node_pool_max_count, 1)

  service_account_id = google_service_account.gitlab_gke_sidekiq_service_account[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project}.svc.id.goog[${var.gke_gitlab_charts_namespace}/gitlab-sidekiq]"
}
resource "google_service_account_iam_member" "gitlab_gke_toolbox_backups_service_account_workload_identity_role" {
  count = (var.supporting_node_pool_count + var.supporting_node_pool_max_count > 0) && local.gitlab_gcs_backups_policy_create ? 1 : 0

  service_account_id = google_service_account.gitlab_gke_toolbox_service_account[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project}.svc.id.goog[${var.gke_gitlab_charts_namespace}/gitlab-toolbox]"
}
resource "google_service_account_iam_member" "gitlab_gke_registry_service_account_workload_identity_role" {
  count = (var.supporting_node_pool_count + var.supporting_node_pool_max_count > 0) && local.gitlab_gcs_registry_policy_create ? 1 : 0

  service_account_id = google_service_account.gitlab_gke_registry_service_account[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project}.svc.id.goog[${var.gke_gitlab_charts_namespace}/gitlab-registry]"
}
