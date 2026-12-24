output "planner" {
  description = "Each of planner_roles granted on the project to who the deployment's plans read as, by the project role: the whole google_project_iam_member"
  value       = google_project_iam_member.planner
}
