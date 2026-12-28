module "google_project_iam_member_executor" {
  source         = "./google_project_iam_member_executor"
  member         = local.write_member
  observer_roles = var.observer_roles
  project_id     = var.project_id
  roles          = var.roles
}
module "google_project_iam_member_planner" {
  source        = "./google_project_iam_member_planner"
  member        = local.read_member
  planner_roles = var.planner_roles
  project_id    = var.project_id
}
