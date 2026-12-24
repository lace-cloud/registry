module "aws_iam_role_plan" {
  source             = "./aws_iam_role_plan"
  assume_role_policy = var.assume_role_policy
  boundary_arn       = var.boundary_arn
  name               = var.name
  path               = var.path
}
module "aws_iam_role_policy_attachment_plan" {
  source      = "./aws_iam_role_policy_attachment_plan"
  plan        = module.aws_iam_role_plan.plan
  policy_arns = var.policy_arns
}
