output "apply_account" {
  value = module.kubernetes_service_account_v1_this.this["apply"].metadata[0].name
}
output "plan_account" {
  value = module.kubernetes_service_account_v1_this.this["plan"].metadata[0].name
}
output "team_namespaces" {
  value = local.team_namespaces
}
