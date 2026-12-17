resource "google_service_account" "executor" {
  account_id   = var.name
  description  = "lace-team=${var.team_id}"
  display_name = "Lace team role ${var.name}"
  project      = var.project_id
}
