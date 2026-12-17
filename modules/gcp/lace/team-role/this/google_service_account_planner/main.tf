resource "google_service_account" "planner" {
  account_id   = "${var.name}-plan"
  description  = "lace-team=${var.team_id}"
  display_name = "Lace team role ${var.name}-plan"
  project      = var.project_id
}
