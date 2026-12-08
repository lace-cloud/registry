output "apply_account" {
  value = kubernetes_service_account_v1.this["apply"].metadata[0].name
}
output "plan_account" {
  value = kubernetes_service_account_v1.this["plan"].metadata[0].name
}
output "team_namespaces" {
  value = local.team_namespaces
}
output "runtime_identities" {
  value = {
    for name, identity in var.runtime_identities : name => {
      account    = kubernetes_service_account_v1.this["run-${name}"].metadata[0].name
      ci_origins = identity.ci_origins
    }
  }
}
