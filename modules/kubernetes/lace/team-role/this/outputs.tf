output "apply_account" {
  value = module.kubernetes_service_account_v1_this.this["apply"].metadata[0].name
}
output "plan_account" {
  value = module.kubernetes_service_account_v1_this.this["plan"].metadata[0].name
}
output "runtime_identities" {
  value = {
    for name, identity in var.runtime_identities : name => {
      account    = module.kubernetes_service_account_v1_this.this["run-${name}"].metadata[0].name
      ci_origins = identity.ci_origins
    }
  }
}
output "team_namespaces" {
  value = local.team_namespaces
}
