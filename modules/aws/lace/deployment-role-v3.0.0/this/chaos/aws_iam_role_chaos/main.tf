resource "aws_iam_role" "chaos" {
  count                = var.chaos != "none" ? 1 : 0
  assume_role_policy   = var.assume_role_policy
  name                 = "${var.name}-chaos"
  path                 = var.path
  permissions_boundary = var.boundary_arn
}
