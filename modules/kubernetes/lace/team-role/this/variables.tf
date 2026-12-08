variable "apply_bindings" {
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "apply_plan_bindings" {
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "plan_bindings" {
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "team_id" {
  type = string
}
variable "machine_accounts" {
  type = list(string)
}
variable "ceiling_namespaces" {
  type = list(string)
}
