output "identity" {
  value = data.cloudflare_user.this.id
}
output "policies" {
  value = var.policies
}
