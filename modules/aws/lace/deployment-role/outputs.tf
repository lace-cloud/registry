output "chaos_role_actions" {
  description = "The actions the chaos role's policies grant, or null when chaos is none"
  value       = module.this.chaos_role_actions
}
output "chaos_role_arn" {
  description = "The ARN of the chaos role, or null when chaos is none"
  value       = module.this.chaos_role_arn
}
output "plan_role_arn" {
  description = "The ARN of the plan role, which a plan or a drift scan of the deployment's Stacks reads as"
  value       = module.this.plan_role_arn
}
output "role_arn" {
  description = "The ARN of the deployment's role"
  value       = module.this.role_arn
}
