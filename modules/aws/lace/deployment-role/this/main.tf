module "chaos" {
  source             = "./chaos"
  assume_role_policy = local.assume_role_policy
  boundary_arn       = var.boundary_arn
  chaos              = var.chaos
  chaos_actions      = var.chaos_actions
  chaos_fis_actions  = var.chaos_fis_actions
  fis_resources      = local.fis_resources
  name               = var.name
  path               = local.path
}
module "plan" {
  source             = "./plan"
  assume_role_policy = local.assume_role_policy
  boundary_arn       = var.boundary_arn
  name               = var.name
  path               = local.path
  policy_arns        = var.policy_arns
}
module "this" {
  source             = "./this"
  assume_role_policy = local.assume_role_policy
  boundary_arn       = var.boundary_arn
  name               = var.name
  path               = local.path
  policy_arns        = var.policy_arns
}
data "aws_caller_identity" "current" {
}
data "aws_partition" "current" {
}
moved {
  from = aws_iam_role.chaos
  to   = module.chaos.module.aws_iam_role_chaos.aws_iam_role.chaos
}
moved {
  from = aws_iam_role_policy.chaos
  to   = module.chaos.module.aws_iam_role_policy_chaos.aws_iam_role_policy.chaos
}
moved {
  from = aws_iam_role_policy.chaos_fis
  to   = module.chaos.module.aws_iam_role_policy_chaos_fis.aws_iam_role_policy.chaos_fis
}
moved {
  from = aws_iam_role.this
  to   = module.this.module.aws_iam_role_this.aws_iam_role.this
}
moved {
  from = aws_iam_role_policy_attachment.this
  to   = module.this.module.aws_iam_role_policy_attachment_this.aws_iam_role_policy_attachment.this
}
