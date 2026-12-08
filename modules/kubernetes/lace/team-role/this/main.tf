# Every ServiceAccount lives in namespace lace: TokenRequest binds a token only to a
# Secret in the ServiceAccount's own namespace (kubernetes v1.36.4
# pkg/registry/core/serviceaccount/storage/token.go:86, :206-208).
locals {
  namespace = "lace"
  accounts = {
    apply        = var.apply_bindings
    "apply-plan" = var.apply_plan_bindings
    plan         = var.plan_bindings
  }
  # A binding listed twice is one grant, made once.
  bindings = distinct(flatten([
    for account, bindings in local.accounts : [
      for binding in bindings : {
        account   = account
        ceiling   = binding.ceiling
        namespace = binding.namespace
        role      = "lace:ceiling:${binding.ceiling}"
      }
    ]
  ]))
  namespaced = [for binding in local.bindings : binding if binding.namespace != null]
  # The namespaces in which the apply account holds a ceiling, each once, sorted.
  team_namespaces = sort(distinct([
    for binding in var.apply_bindings : binding.namespace if binding.namespace != null
  ]))
  # The team's namespaces it claims: each one a ceiling of the cluster names, the only
  # namespaces whose role the cluster's connection makes. A ceiling held across the cluster
  # may be bound in any other namespace, which gets its RoleBinding and no claim. "The
  # `setintersection` result is an unordered set", so it is sorted
  # (https://developer.hashicorp.com/terraform/language/functions/setintersection, fetched
  # 2026-12-08T19:04Z).
  claimed_namespaces = sort(setintersection(local.team_namespaces, var.ceiling_namespaces))
}
resource "kubernetes_service_account_v1" "this" {
  for_each = local.accounts
  metadata {
    name      = "team-${var.team_id}-${each.key}"
    namespace = local.namespace
  }
}
# The cluster's namespaces, by name: "It can be used to check for existence of a specific
# namespaces", its `namespaces` "The list of all namespaces in the cluster"
# (https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.6.0/docs/data-sources/all_namespaces.md,
# fetched 2026-12-08T18:05Z). The anchor lists namespaces. A RoleBinding is made only in a
# namespace that exists: the NamespaceLifecycle admission controller "ensures that requests
# in a non-existent `Namespace` are rejected"
# (https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#namespacelifecycle,
# fetched 2026-12-08T18:05Z). A namespace made after an apply holds its RoleBindings from
# the next one.
data "kubernetes_all_namespaces" "this" {}
# A RoleBinding grants a ClusterRole's permissions inside the RoleBinding's own namespace
# (https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding).
# A binding's name may hold a colon: Kubernetes holds RBAC names to path segment names
# (kubernetes v1.36.4 pkg/apis/rbac/validation/validation.go:32-34).
resource "kubernetes_role_binding_v1" "this" {
  for_each = {
    for binding in local.namespaced :
    "${binding.namespace}/${binding.account}:${binding.ceiling}" => binding
    if contains(data.kubernetes_all_namespaces.this.namespaces, binding.namespace)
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
# The team's claim on each namespace it claims: the apply account and its plan identity
# bound across the cluster to the namespace's name role, which the cluster's connection
# makes for each namespace a ceiling names. A Runner's plan dry-runs as the plan identity,
# and a dry run meets the cluster's rules as the apply does, so both hold each claim. A
# ClusterRoleBinding names no namespace, so the claim is made whether or not the namespace
# exists, and the team makes a namespace its claim lets it make.
resource "kubernetes_cluster_role_binding_v1" "namespace" {
  for_each = toset(local.claimed_namespaces)
  metadata {
    name = "${kubernetes_service_account_v1.this["apply"].metadata[0].name}:namespace:${each.key}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "lace:namespace:${each.key}"
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this["apply"].metadata[0].name
    namespace = local.namespace
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this["apply-plan"].metadata[0].name
    namespace = local.namespace
  }
}
# The team's claim on each machine account it may run the cluster's machines as: the apply
# account and its plan identity bound across the cluster to the account's name role, which
# the cluster's connection makes for each machine account it lists.
resource "kubernetes_cluster_role_binding_v1" "machine_account" {
  for_each = toset(var.machine_accounts)
  metadata {
    name = "${kubernetes_service_account_v1.this["apply"].metadata[0].name}:machine-account:${each.key}"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "lace:machine-account:${each.key}"
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this["apply"].metadata[0].name
    namespace = local.namespace
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.this["apply-plan"].metadata[0].name
    namespace = local.namespace
  }
}
