locals {
  # Who holds the role's project roles: the two accounts an org admin made for the
  # role where it names them, else the deployment's two principal sets in the pool.
  write_member = var.accounts == null ? var.executor_member : "serviceAccount:${var.accounts.write}"
  read_member  = var.accounts == null ? var.planner_member : "serviceAccount:${var.accounts.read}"
}
