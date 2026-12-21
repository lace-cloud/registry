output "identity" {
  description = "The Cloudflare user id of the account's Lace member, as whom every token Lace mints for the deployment acts"
  value       = module.this.identity
}
output "policies" {
  description = "The deployment's policies, which every token Lace mints for the deployment's jobs stays within"
  value       = module.this.policies
}
