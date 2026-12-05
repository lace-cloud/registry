output "identity" {
  description = "The username of the account's restricted Lace user, as whom every token Lace mints for the team acts"
  value       = module.this.identity
}
output "scopes" {
  description = "The team's scopes, which every token Lace mints for the team's jobs stays within"
  value       = module.this.scopes
}
