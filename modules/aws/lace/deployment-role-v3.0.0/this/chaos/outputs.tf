output "aws_iam_role_chaos" {
  value = module.aws_iam_role_chaos.chaos
}
output "chaos" {
  value = module.aws_iam_role_policy_chaos.chaos
}
output "chaos_fis" {
  value = module.aws_iam_role_policy_chaos_fis.chaos_fis
}
