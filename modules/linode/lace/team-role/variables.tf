variable "name" {
  description = "The role's name, which Lace shows it by. It names nothing in Akamai Cloud: the role makes nothing there."
  type        = string
}
variable "scopes" {
  description = "The scopes each token Lace mints for the team's jobs stays within, each inside the scopes of the token the account's restricted Lace user made. None is an account scope: a token holding account:read_write makes tokens of its own."
  type        = list(string)
  # startswith is a Terraform function from v1.3.0 on, the least version versions.tf admits
  # (https://github.com/hashicorp/terraform/blob/v1.3.0/CHANGELOG.md).
  validation {
    condition     = alltrue([for scope in var.scopes : !startswith(scope, "account:")])
    error_message = "scopes must hold no account scope (account:read_only or account:read_write)."
  }
}
