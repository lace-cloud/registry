# The deployment's claim on each namespace it claims: the apply account and its plan identity
# bound across the cluster to the namespace's name role, which the cluster's connection
# makes for each namespace a ceiling names. A Runner's plan dry-runs as the plan identity,
# and a dry run meets the cluster's rules as the apply does, so both hold each claim. A
# ClusterRoleBinding names no namespace, so the claim is made whether or not the namespace
# exists, and the deployment makes a namespace its claim lets it make.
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
  subject {
    kind      = "ServiceAccount"
    name      = var.this["apply-plan"].metadata[0].name
    namespace = var.namespace
  }
}
