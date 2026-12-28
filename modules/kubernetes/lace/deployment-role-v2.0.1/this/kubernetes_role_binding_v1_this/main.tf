# The cluster's namespaces, by name: "It can be used to check for existence of a specific
# namespaces", its `namespaces` "The list of all namespaces in the cluster"
# (https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.6.0/docs/data-sources/all_namespaces.md,
# fetched 2026-12-08T18:05Z). The anchor lists namespaces. A RoleBinding is made only in a
# namespace that exists: the NamespaceLifecycle admission controller "ensures that requests
# in a non-existent `Namespace` are rejected"
# (https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#namespacelifecycle,
# fetched 2026-12-08T18:05Z). A namespace made after an apply holds its RoleBindings from
# the next one.
data "kubernetes_all_namespaces" "this" {
}
# A RoleBinding grants a ClusterRole's permissions inside the RoleBinding's own namespace
# (https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding).
# A binding's name may hold a colon: Kubernetes holds RBAC names to path segment names
# (kubernetes v1.36.4 pkg/apis/rbac/validation/validation.go:32-34).
resource "kubernetes_role_binding_v1" "this" {
  for_each = {
    for binding in var.namespaced :
    "${binding.namespace}/${binding.account}:${binding.ceiling}" => binding
    if contains(data.kubernetes_all_namespaces.this.namespaces, binding.namespace)
  }
  metadata {
    name      = "${var.this[each.value.account].metadata[0].name}:${each.value.ceiling}"
    namespace = each.value.namespace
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
