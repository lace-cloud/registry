output "identity" {
  value = data.linode_profile.this.username
}
output "scopes" {
  value = var.scopes
}
