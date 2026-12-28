resource "kubernetes_service_account_v1" "this" {
  for_each = var.accounts
  metadata {
    name      = "team-${var.deployment_id}-${each.key}"
    namespace = var.namespace
  }
}
