output "apply_account" {
  description = "The name of the ServiceAccount in namespace lace that the team's Runs apply as"
  value       = module.this.apply_account
}
output "plan_account" {
  description = "The name of the ServiceAccount in namespace lace that a plan on a person's machine reads as"
  value       = module.this.plan_account
}
output "runtime_identities" {
  description = "Each runtime identity by its name: its ServiceAccount's name (identity) and namespace, and the IDs of the trusted CI origins whose jobs may act as it"
  value       = module.this.runtime_identities
}
