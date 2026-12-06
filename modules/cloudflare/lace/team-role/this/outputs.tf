output "identity" {
  value = data.cloudflare_user.this.email
}
output "policies" {
  value = var.policies
}
