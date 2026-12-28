resource "google_project_iam_member" "planner" {
  for_each = toset(var.planner_roles)
  member   = var.member
  project  = var.project_id
  role     = each.value
}
