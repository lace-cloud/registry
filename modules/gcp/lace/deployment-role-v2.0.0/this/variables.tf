variable "accounts" {
  type = object({
    read  = string
    write = string
  })
  default = null
}
variable "executor_member" {
  type = string
}
variable "observer_roles" {
  type = list(string)
}
variable "planner_member" {
  type = string
}
variable "planner_roles" {
  type = list(string)
}
variable "project_id" {
  type = string
}
variable "roles" {
  type = list(string)
}
