module "aws_iam_role_chaos" {
  source             = "./aws_iam_role_chaos"
  assume_role_policy = var.assume_role_policy
  boundary_arn       = var.boundary_arn
  chaos              = var.chaos
  name               = var.name
  path               = var.path
}
module "aws_iam_role_policy_chaos" {
  source                   = "./aws_iam_role_policy_chaos"
  aws_iam_role_chaos_chaos = module.aws_iam_role_chaos.chaos
  chaos                    = var.chaos
  chaos_actions            = var.chaos_actions
}
module "aws_iam_role_policy_chaos_fis" {
  source                   = "./aws_iam_role_policy_chaos_fis"
  aws_iam_role_chaos_chaos = module.aws_iam_role_chaos.chaos
  chaos                    = var.chaos
  chaos_fis_actions        = var.chaos_fis_actions
  fis_resources            = var.fis_resources
}
