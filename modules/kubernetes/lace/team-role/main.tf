module "this" {
  source              = "./this"
  apply_bindings      = var.apply_bindings
  apply_plan_bindings = var.apply_plan_bindings
  ceiling_namespaces  = var.ceiling_namespaces
  machine_accounts    = var.machine_accounts
  plan_bindings       = var.plan_bindings
  team_id             = var.team_id
}
