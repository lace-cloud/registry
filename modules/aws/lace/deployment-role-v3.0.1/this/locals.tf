locals {
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Federated = var.oidc_provider_arn }
        Action    = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = { "${var.issuer_host}:aud" = var.oidc_audiences }
          StringLike   = { "${var.issuer_host}:sub" = "org:${var.org_id}:team:${var.deployment_id}:*" }
        }
      },
    ]
  })
  fis_resources = [
    "arn:${data.aws_partition.current.partition}:fis:*:${data.aws_caller_identity.current.account_id}:experiment-template/*",
    "arn:${data.aws_partition.current.partition}:fis:*:${data.aws_caller_identity.current.account_id}:experiment/*",
  ]
  path = "/lace/team/${var.deployment_id}/"
}
