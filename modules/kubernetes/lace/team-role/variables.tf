variable "apply_bindings" {
  description = "The ceilings the account the team's Runs apply as holds: each binding names one of the cluster's ceilings and the namespace the account holds it in, or null to hold it across the cluster."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "plan_bindings" {
  description = "The ceilings the account a plan on a person's machine reads as holds, bound as apply_bindings are. Each ceiling only reads."
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "runtime_identities" {
  description = "The identities the team's infrastructure and its trusted CI jobs act as, by name: each one's ceilings, bound as apply_bindings are, and the IDs of the trusted CI origins whose jobs Lace may issue a short-lived credential as it."
  type = map(object({
    bindings = list(object({
      ceiling   = string
      namespace = string
    }))
    ci_origins = list(string)
  }))
  default = {}
  # Each name ends a ServiceAccount's name, team-<team_id>-<name>, so it is an RFC 1123
  # label name (https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#dns-label-names),
  # and neither apply nor plan, which name the team's own two accounts.
  validation {
    condition = alltrue([
      for name in keys(var.runtime_identities) :
      can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", name)) && !contains(["apply", "plan"], name)
    ])
    error_message = "Each runtime identity's name must be 1 to 63 lowercase letters, digits or hyphens, starting with a letter and ending with a letter or digit, and neither apply nor plan."
  }
}
variable "team_id" {
  description = "Derived by Lace. The Lace team that owns the role: every ServiceAccount it makes is named team-<team_id>-<name>."
  type        = string
}
