variable "apply_bindings" {
  description = "Bindings for the apply account, which the deployment's Runs apply as: each names one of the cluster's ceilings and the namespace the account holds it in, or null to hold it across the cluster."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "apply_plan_bindings" {
  description = "Derived by Lace. Bindings for the apply account's plan identity, which a Runner's plan of the deployment's Stacks runs as: the plan twin of each ceiling the apply account holds, where it holds it, each shaped as in apply_bindings."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "ceiling_namespaces" {
  description = "Derived by Lace. The namespaces the cluster's ceilings name, each of which the cluster's connection makes a namespace role for: the deployment claims each of its namespaces that is one of them."
  type        = list(string)
  default     = []
}
variable "deployment_id" {
  description = "Derived by Lace. The Lace deployment that owns the role: its ServiceAccounts are named team-<deployment_id>-apply, team-<deployment_id>-apply-plan and team-<deployment_id>-plan."
  type        = string
}
variable "machine_accounts" {
  description = "Derived by Lace. The machine accounts the deployment may run the cluster's machines as: each the cluster's connection lists that one of the deployment's connections to the account hosting the cluster may act as."
  type        = list(string)
  default     = []
}
variable "plan_bindings" {
  description = "Bindings for the plan account, which a plan on a person's machine reads as, each shaped as in apply_bindings."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
