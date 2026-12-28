output "chaos_role_actions" {
  value = var.chaos == "none" ? null : distinct(flatten([
    for policy in concat(module.chaos.chaos, module.chaos.chaos_fis) : [
      for statement in jsondecode(policy.policy).Statement : statement.Action
    ]
  ]))
}
output "chaos_role_arn" {
  value = one(module.chaos.aws_iam_role_chaos[*].arn)
}
output "plan_role_arn" {
  value = module.plan.arn
}
output "role_arn" {
  value = module.this.arn
}
