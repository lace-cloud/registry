# Lace reads each output below off the role Stack's state, and reads no output Terraform
# marks sensitive, so each states `sensitive = false`, its default ("Default: `false`",
# https://developer.hashicorp.com/terraform/language/block/output, fetched 2026-12-08T18:05Z).
output "apply_account" {
  description = "The name of the ServiceAccount in namespace lace that the deployment's Runs apply as"
  value       = module.this.apply_account
  sensitive   = false
}
output "plan_account" {
  description = "The name of the ServiceAccount in namespace lace that a plan on a person's machine reads as"
  value       = module.this.plan_account
  sensitive   = false
}
output "runtime_identities" {
  description = "Each runtime identity by name: the name of its ServiceAccount in namespace lace (account) and the trusted CI origins whose jobs may act as it, by id (ci_origins)"
  value       = module.this.runtime_identities
  sensitive   = false
}
output "team_namespaces" {
  description = "Each namespace in which the apply account holds a ceiling, sorted"
  value       = module.this.team_namespaces
  sensitive   = false
}
