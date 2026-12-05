output "apply_account" {
  value = kubernetes_service_account_v1.this["apply"].metadata[0].name
}
output "plan_account" {
  value = kubernetes_service_account_v1.this["plan"].metadata[0].name
}
output "runtime_identities" {
  value = {
    for name, identity in var.runtime_identities : name => {
      ci_origins = identity.ci_origins
      identity   = kubernetes_service_account_v1.this[name].metadata[0].name
      namespace  = kubernetes_service_account_v1.this[name].metadata[0].namespace
    }
  }
}
