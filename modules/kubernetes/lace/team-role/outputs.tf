output "apply_account" {
  description = "The name of the ServiceAccount in namespace lace that the team's Runs apply as"
  value       = module.this.apply_account
}
output "plan_account" {
  description = "The name of the ServiceAccount in namespace lace that a plan on a person's machine reads as"
  value       = module.this.plan_account
}
output "runtime_identities" {
  description = "Each runtime identity by name: the name of its ServiceAccount in namespace lace (account) and the trusted CI origins whose jobs may act as it, by id (ci_origins)"
  value       = module.this.runtime_identities
}
output "team_namespaces" {
  description = "Each namespace in which the apply account holds a ceiling, sorted"
  value       = module.this.team_namespaces
}
