module "google_project_iam_member_executor" {
  source         = "./google_project_iam_member_executor"
  executor       = module.google_service_account_executor.executor
  observer_roles = var.observer_roles
  project_id     = var.project_id
  roles          = var.roles
}
module "google_project_iam_member_planner" {
  source        = "./google_project_iam_member_planner"
  planner       = module.google_service_account_planner.planner
  planner_roles = var.planner_roles
  project_id    = var.project_id
}
module "google_service_account_executor" {
  source        = "./google_service_account_executor"
  deployment_id = var.deployment_id
  name          = var.name
  project_id    = var.project_id
}
module "google_service_account_iam_member_executor_federation" {
  source          = "./google_service_account_iam_member_executor_federation"
  executor        = module.google_service_account_executor.executor
  executor_member = var.executor_member
}
module "google_service_account_iam_member_planner_federation" {
  source         = "./google_service_account_iam_member_planner_federation"
  planner        = module.google_service_account_planner.planner
  planner_member = var.planner_member
}
module "google_service_account_planner" {
  source        = "./google_service_account_planner"
  deployment_id = var.deployment_id
  name          = var.name
  project_id    = var.project_id
}
moved {
  from = google_project_iam_member.executor
  to   = module.google_project_iam_member_executor.google_project_iam_member.executor
}
moved {
  from = google_project_iam_member.planner
  to   = module.google_project_iam_member_planner.google_project_iam_member.planner
}
moved {
  from = google_service_account.executor
  to   = module.google_service_account_executor.google_service_account.executor
}
moved {
  from = google_service_account.planner
  to   = module.google_service_account_planner.google_service_account.planner
}
moved {
  from = google_service_account_iam_member.executor_federation
  to   = module.google_service_account_iam_member_executor_federation.google_service_account_iam_member.executor_federation
}
moved {
  from = google_service_account_iam_member.planner_federation
  to   = module.google_service_account_iam_member_planner_federation.google_service_account_iam_member.planner_federation
}
