variable "name" {
  description = "The role's name, which Lace shows it by. It names nothing in Cloudflare: the role makes nothing there."
  type        = string
}
variable "policies" {
  description = "The policies each token Lace mints for the team's jobs stays within, each inside the permissions of the account's Lace member: Cloudflare permission group ids and the resources they apply to (the account, a zone, or an R2 bucket for the bucket-item groups)."
  type = list(object({
    permission_groups = list(string)
    resources         = map(string)
  }))
}
