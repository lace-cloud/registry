output "identity" {
  value     = var.accounts == null ? var.executor_member : var.accounts.write
  sensitive = false
}
output "read_account" {
  value     = var.accounts == null ? null : var.accounts.read
  sensitive = false
}
