resource "aws_iam_role_policy" "chaos" {
  count = var.chaos != "none" ? 1 : 0
  name  = "lace-chaos-actuation"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ChaosActuation"
        Effect   = "Allow"
        Action   = var.chaos_actions
        Resource = "*"
      },
    ]
  })
  role = var.aws_iam_role_chaos_chaos[0].name
}
