resource "google_service_account_iam_member" "executor_federation" {
  member             = var.executor_member
  role               = "roles/iam.workloadIdentityUser"
  service_account_id = var.executor.name
}
