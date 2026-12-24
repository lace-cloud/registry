resource "aws_iam_role" "plan" {
  assume_role_policy   = var.assume_role_policy
  name                 = "${var.name}-plan"
  path                 = var.path
  permissions_boundary = var.boundary_arn
}
