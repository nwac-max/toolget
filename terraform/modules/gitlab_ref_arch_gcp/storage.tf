resource "google_storage_bucket" "gitlab_object_storage_buckets" {
  for_each = toset(var.object_storage_buckets)

  name          = "${var.object_storage_prefix != null ? var.object_storage_prefix : var.prefix}-${each.value}"
  location      = var.object_storage_location
  force_destroy = var.object_storage_force_destroy

  uniform_bucket_level_access = true
  public_access_prevention    = true

  versioning {
    enabled = var.object_storage_versioning
  }

  labels = var.object_storage_labels
}

resource "google_storage_bucket_iam_member" "gitlab_rails_object_storage_buckets_member" {
  for_each = var.gitlab_rails_node_count > 0 ? google_storage_bucket.gitlab_object_storage_buckets : tomap({})

  bucket = each.value.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${module.gitlab_rails.service_account_email}"
}

resource "google_storage_bucket_iam_member" "gitlab_sidekiq_object_storage_buckets_member" {
  for_each = var.sidekiq_node_count > 0 ? google_storage_bucket.gitlab_object_storage_buckets : tomap({})

  bucket = each.value.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${module.sidekiq.service_account_email}"
}
