output "identity" {
  description = "The username of the account's restricted Lace user, as whom every token Lace mints for the deployment acts"
  value       = module.this.identity
}
output "scopes" {
  description = "The deployment's scopes, which every token Lace mints for the deployment's jobs stays within"
  value       = module.this.scopes
}
