resource "aws_iam_role_policy" "chaos_fis" {
  count = var.chaos == "fis" ? 1 : 0
  name  = "lace-chaos-fis"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "FisExperiments"
        Effect   = "Allow"
        Action   = var.chaos_fis_actions.experiment
        Resource = var.fis_resources
      },
      {
        Sid      = "FisList"
        Effect   = "Allow"
        Action   = var.chaos_fis_actions.unscoped
        Resource = "*"
      },
      {
        Sid       = "FisServiceLinkedRole"
        Effect    = "Allow"
        Action    = var.chaos_fis_actions.service_linked_role
        Resource  = "*"
        Condition = { StringEquals = { "iam:AWSServiceName" = "fis.amazonaws.com" } }
      },
    ]
  })
  role = var.aws_iam_role_chaos_chaos[0].name
}
