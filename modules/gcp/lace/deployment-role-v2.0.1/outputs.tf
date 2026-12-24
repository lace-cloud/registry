output "identity" {
  description = "Who the deployment's Runs apply as: the write account's email where the role names accounts, else the principal set of the deployment's executor identity"
  value       = module.this.identity
  sensitive   = false
}
output "read_account" {
  description = "The read account's email, which a plan on a person's machine reads as, where the role names accounts; null otherwise"
  value       = module.this.read_account
  sensitive   = false
}
