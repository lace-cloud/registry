module "this" {
  source            = "./this"
  boundary_arn      = var.boundary_arn
  chaos             = var.chaos
  chaos_actions     = var.chaos_actions
  chaos_fis_actions = var.chaos_fis_actions
  deployment_id     = var.deployment_id
  issuer_host       = var.issuer_host
  name              = var.name
  oidc_audiences    = var.oidc_audiences
  oidc_provider_arn = var.oidc_provider_arn
  org_id            = var.org_id
  policy_arns       = var.policy_arns
}
