locals {
  # Who holds the role's project roles: the two accounts an org admin made for the
  # role where it names them, else the team's two principal sets in the pool.
  write_member = var.accounts == null ? var.executor_member : "serviceAccount:${var.accounts.write}"
  read_member  = var.accounts == null ? var.planner_member : "serviceAccount:${var.accounts.read}"
}
resource "google_project_iam_member" "executor" {
  for_each = toset(concat(var.roles, var.observer_roles))
  member   = local.write_member
  project  = var.project_id
  role     = each.value
}
resource "google_project_iam_member" "planner" {
  for_each = toset(var.planner_roles)
  member   = local.read_member
  project  = var.project_id
  role     = each.value
}
