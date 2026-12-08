variable "apply_bindings" {
  description = "Bindings for the apply account, which the team's Runs apply as: each names one of the cluster's ceilings and the namespace the account holds it in, or null to hold it across the cluster."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "plan_bindings" {
  description = "Bindings for the plan account, which a plan on a person's machine reads as, each shaped as in apply_bindings."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "apply_plan_bindings" {
  description = "Derived by Lace. Bindings for the apply account's plan identity, which a Runner's plan of the team's Stacks runs as: the plan twin of each ceiling the apply account holds, where it holds it, each shaped as in apply_bindings."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "team_id" {
  description = "Derived by Lace. The Lace team that owns the role: its three ServiceAccounts are named team-<team_id>-apply, team-<team_id>-apply-plan and team-<team_id>-plan."
  type        = string
}
variable "machine_accounts" {
  description = "Derived by Lace. The machine accounts the team may run the cluster's machines as: each the cluster's connection lists that one of the team's connections to the account hosting the cluster may act as."
  type        = list(string)
  default     = []
}
variable "ceiling_namespaces" {
  description = "Derived by Lace. The namespaces the cluster's ceilings name, each of which the cluster's connection makes a namespace role for: the team claims each of its namespaces that is one of them."
  type        = list(string)
  default     = []
}
