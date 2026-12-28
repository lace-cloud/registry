variable "name" {
  description = "The role's name, which Lace shows it by. It names nothing in Akamai Cloud: the role makes nothing there."
  type        = string
}
variable "scopes" {
  description = "The scopes each token Lace mints for the deployment's jobs stays within, each inside the scopes of the token the account's restricted Lace user made."
  type        = list(string)
}
