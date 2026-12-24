# The deployment's claim on each machine account it may run the cluster's machines as: the apply
# account and its plan identity bound across the cluster to the account's name role, which
# the cluster's connection makes for each machine account it lists. A Runner's plan dry-runs
# as the plan identity, and a dry run meets the cluster's rules as the apply does, so both
# hold each claim.
resource "kubernetes_cluster_role_binding_v1" "machine_account" {
  for_each = toset(var.machine_accounts)
  metadata {
    name = "${var.this["apply"].metadata[0].name}:machine-account:${each.key}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "lace:machine-account:${each.key}"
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
