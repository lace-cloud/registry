resource "google_project_iam_member" "planner" {
  for_each = toset(var.planner_roles)
  member   = "serviceAccount:${var.planner.email}"
  project  = var.project_id
  role     = each.value
}
