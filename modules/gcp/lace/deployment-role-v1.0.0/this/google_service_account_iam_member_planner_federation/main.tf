resource "google_service_account_iam_member" "planner_federation" {
  member             = var.planner_member
  role               = "roles/iam.workloadIdentityUser"
  service_account_id = var.planner.name
}
