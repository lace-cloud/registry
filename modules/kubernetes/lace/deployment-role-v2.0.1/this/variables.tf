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
variable "ceiling_namespaces" {
  type = list(string)
}
variable "deployment_id" {
  type = string
}
variable "machine_accounts" {
  type = list(string)
}
variable "plan_bindings" {
  type = list(object({
    ceiling   = string
    namespace = string
  }))
}
variable "runtime_identities" {
  type = map(object({
    bindings = list(object({
      ceiling   = string
      namespace = string
    }))
    ci_origins = list(string)
  }))
}
