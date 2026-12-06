output "apply_account" {
  description = "The name of the ServiceAccount in namespace lace that the team's Runs apply as"
  value       = module.this.apply_account
}
output "plan_account" {
  description = "The name of the ServiceAccount in namespace lace that a plan on a person's machine reads as"
  value       = module.this.plan_account
}
