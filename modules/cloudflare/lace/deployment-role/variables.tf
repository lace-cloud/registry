variable "name" {
  description = "The role's name, which Lace shows it by. It names nothing in Cloudflare: the role makes nothing there."
  type        = string
}
variable "policies" {
  description = "The policies each token Lace mints for the deployment's jobs stays within, each inside the permissions of the account's Lace member, as Lace resolves them from the account's ceiling: each permission group by name, with the id Cloudflare mints a token with and the read group it pairs with (null for a group with none), and the one resource they apply to: the account (kind account), a zone (kind zone, zoneId) or an R2 bucket for the bucket-item groups (kind bucket, bucket, jurisdiction)."
  type = list(object({
    groups = list(object({
      name = string
      id   = string
      read = object({
        name = string
        id   = string
      })
    }))
    resource = object({
      kind         = string
      zoneId       = optional(string)
      bucket       = optional(string)
      jurisdiction = optional(string)
    })
  }))
}
