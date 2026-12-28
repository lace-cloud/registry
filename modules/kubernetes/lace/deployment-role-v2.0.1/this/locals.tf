locals {
  # Each account's bindings by its key, which ends its name, team-<deployment_id>-<key>: the apply
  # account, its plan identity and the plan account, and each runtime identity's, keyed
  # run-<name>, so no runtime identity's account is ever named as one of those three. Lace
  # names the plan identity from the apply account's name, with -plan after it, so its key
  # is the apply account's, then -plan.
  accounts = merge(
    { apply = var.apply_bindings, "apply-plan" = var.apply_plan_bindings, plan = var.plan_bindings },
    { for name, identity in var.runtime_identities : "run-${name}" => identity.bindings },
  )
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
  # The deployment's namespaces it claims: each one a ceiling of the cluster names, the only
  # namespaces whose role the cluster's connection makes. A ceiling held across the cluster
  # may be bound in any other namespace, which gets its RoleBinding and no claim. "The
  # `setintersection` result is an unordered set", so it is sorted
  # (https://developer.hashicorp.com/terraform/language/functions/setintersection, fetched
  # 2026-12-08T19:04Z).
  claimed_namespaces = sort(setintersection(local.team_namespaces, var.ceiling_namespaces))
  # Every ServiceAccount lives in namespace lace: TokenRequest binds a token only to a
  # Secret in the ServiceAccount's own namespace (kubernetes v1.36.4
  # pkg/registry/core/serviceaccount/storage/token.go:86, :206-208).
  namespace  = "lace"
  namespaced = [for binding in local.bindings : binding if binding.namespace != null]
  # The namespaces in which the apply account holds a ceiling, each once, sorted.
  team_namespaces = sort(distinct([
    for binding in var.apply_bindings : binding.namespace if binding.namespace != null
  ]))
}
