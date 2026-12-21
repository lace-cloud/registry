resource "kubernetes_cluster_role_binding_v1" "this" {
  for_each = {
    for binding in var.bindings :
    "${binding.account}:${binding.ceiling}" => binding if binding.namespace == null
  }
  metadata {
    name = "${var.this[each.value.account].metadata[0].name}:${each.value.ceiling}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = each.value.role
  }
  subject {
    kind      = "ServiceAccount"
    name      = var.this[each.value.account].metadata[0].name
    namespace = var.namespace
  }
}
