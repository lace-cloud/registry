variable "apply_bindings" {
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
