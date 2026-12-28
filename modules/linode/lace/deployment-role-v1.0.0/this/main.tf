# Reads GET /v4/profile, which takes no OAuth scope, only the view_profile permission
# (https://techdocs.akamai.com/linode-api/reference/get-profile;
# https://github.com/linode/terraform-provider-linode/blob/v4.10.0/docs/data-sources/profile.md).
data "linode_profile" "this" {}
