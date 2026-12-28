# Reads GET /user, which takes User Details Read (or Write) on the member's own user
# (https://github.com/cloudflare/terraform-provider-cloudflare/blob/v5.29.0/docs/data-sources/user.md).
data "cloudflare_user" "this" {}
