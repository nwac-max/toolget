resource "google_project_iam_member" "logging_writer" {
  count = local.create_service_account && contains(var.service_account_profiles, "logging_writer") ? 1 : 0

  project = var.project
  role    = "roles/logging.logWriter"
  member  = google_service_account.gitlab[0].member
}
