module "aws_iam_role_policy_attachment_this" {
  source      = "./aws_iam_role_policy_attachment_this"
  policy_arns = var.policy_arns
  this        = module.aws_iam_role_this.this
}
module "aws_iam_role_this" {
  source             = "./aws_iam_role_this"
  assume_role_policy = var.assume_role_policy
  boundary_arn       = var.boundary_arn
  name               = var.name
  path               = var.path
}
