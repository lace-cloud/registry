variable "apply_bindings" {
  description = "The ceilings the apply account holds, the account the team's Runs apply as: each names one of the cluster's ceilings and the namespace it is held in, or null to hold it across the cluster."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "plan_bindings" {
  description = "The ceilings the plan account holds, the account a plan on a person's machine reads as, bound as apply_bindings are."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "team_id" {
  description = "Derived by Lace. The Lace team that owns the role: its two ServiceAccounts are named team-<team_id>-apply and team-<team_id>-plan."
  type        = string
}
