# Every ServiceAccount lives in namespace lace: TokenRequest binds a token only to a
# Secret in the ServiceAccount's own namespace (kubernetes v1.36.4
# pkg/registry/core/serviceaccount/storage/token.go:86, :206-208).
locals {
  namespace = "lace"
  accounts = merge(
    { for name, identity in var.runtime_identities : name => identity.bindings },
    { apply = var.apply_bindings, plan = var.plan_bindings },
  )
  bindings = flatten([
    for account, bindings in local.accounts : [
      for binding in bindings : {
        account   = account
        ceiling   = binding.ceiling
        namespace = binding.namespace
        role      = "lace:ceiling:${binding.ceiling}"
      }
    ]
  ])
}
resource "kubernetes_service_account_v1" "this" {
  for_each = local.accounts
  metadata {
    name      = "team-${var.team_id}-${each.key}"
    namespace = local.namespace
  }
}
# A RoleBinding grants a ClusterRole's permissions inside the RoleBinding's own namespace
# (https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding).
# A binding's name may hold a colon: Kubernetes holds RBAC names to path segment names
# (kubernetes v1.36.4 pkg/apis/rbac/validation/validation.go:32-34).
resource "kubernetes_role_binding_v1" "this" {
  for_each = {
    for binding in local.bindings :
    "${binding.namespace}/${binding.account}:${binding.ceiling}" => binding if binding.namespace != null
  }
  metadata {
    name      = "${kubernetes_service_account_v1.this[each.value.account].metadata[0].name}:${each.value.ceiling}"
    namespace = each.value.namespace
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = each.value.role
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this[each.value.account].metadata[0].name
    namespace = local.namespace
  }
}
resource "kubernetes_cluster_role_binding_v1" "this" {
  for_each = {
    for binding in local.bindings :
    "${binding.account}:${binding.ceiling}" => binding if binding.namespace == null
  }
  metadata {
    name = "${kubernetes_service_account_v1.this[each.value.account].metadata[0].name}:${each.value.ceiling}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = each.value.role
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this[each.value.account].metadata[0].name
    namespace = local.namespace
  }
}
