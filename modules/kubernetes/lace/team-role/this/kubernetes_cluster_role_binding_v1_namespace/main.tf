# The team's claim on each namespace it claims: the apply account bound across the cluster
# to the namespace's name role, which the cluster's connection makes for each namespace a
# ceiling names. A ClusterRoleBinding names no namespace, so the claim is made whether or
# not the namespace exists, and the team makes a namespace its claim lets it make.
resource "kubernetes_cluster_role_binding_v1" "namespace" {
  for_each = toset(var.claimed_namespaces)
  metadata {
    name = "${var.this["apply"].metadata[0].name}:namespace:${each.key}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "lace:namespace:${each.key}"
  }
  subject {
    kind      = "ServiceAccount"
    name      = var.this["apply"].metadata[0].name
    namespace = var.namespace
  }
}
