variable "accounts" {
  description = "Two service accounts an org admin made in the project for this role alone: `write`, which holds roles and observer_roles, and `read`, which holds planner_roles. Null where the role names none, and the deployment's principal sets hold them."
  type = object({
    read  = string
    write = string
  })
  default = null
}
variable "deployment_id" {
  description = "Derived by Lace. The Lace deployment that owns the role."
  type        = string
}
variable "executor_member" {
  description = "Derived by Lace. The principal set of the role's executor identity in the organization's workload identity pool: it holds roles and observer_roles where the role names no accounts."
  type        = string
}
variable "name" {
  description = "The role's name, which Lace shows it by. It names nothing in Google Cloud: the role makes no account there."
  type        = string
}
variable "observer_roles" {
  description = "Derived by Lace. The project roles Lace's own reads of the project need, held beside roles."
  type        = list(string)
}
variable "org_id" {
  description = "Derived by Lace. The Lace organization the deployment belongs to."
  type        = string
}
variable "planner_member" {
  description = "Derived by Lace. The principal set of the role's planner identity in the organization's workload identity pool: it holds planner_roles where the role names no accounts."
  type        = string
}
variable "planner_roles" {
  description = "Derived by Lace. The read roles a plan holds: the metadata a plan's refresh reads, and a content read only where one of roles carries it."
  type        = list(string)
}
variable "project_id" {
  description = "Derived by Lace. The Google Cloud project an org admin connected, where the role's project roles are granted."
  type        = string
}
variable "roles" {
  description = "The project roles the deployment's Runs apply with, each inside the project's ceiling."
  type        = list(string)
}
