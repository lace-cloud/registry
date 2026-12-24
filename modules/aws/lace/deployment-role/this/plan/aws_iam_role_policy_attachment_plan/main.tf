resource "aws_iam_role_policy_attachment" "plan" {
  for_each   = toset(var.policy_arns)
  policy_arn = each.value
  role       = var.plan.name
}
