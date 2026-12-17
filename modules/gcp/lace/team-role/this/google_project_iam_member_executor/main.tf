resource "google_project_iam_member" "executor" {
  for_each = toset(concat(var.roles, var.observer_roles))
  member   = "serviceAccount:${var.executor.email}"
  project  = var.project_id
  role     = each.value
}
