output "identity" {
  description = "The Cloudflare user id of the account's Lace member, as whom every token Lace mints for the team acts"
  value       = module.this.identity
}
output "policies" {
  description = "The team's policies, which every token Lace mints for the team's jobs stays within"
  value       = module.this.policies
}
