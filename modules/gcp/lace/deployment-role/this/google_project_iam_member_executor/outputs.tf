output "executor" {
  description = "Each of roles and observer_roles granted on the project to who the deployment's Runs apply as, by the project role: the whole google_project_iam_member"
  value       = google_project_iam_member.executor
}
