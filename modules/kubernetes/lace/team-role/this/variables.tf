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
variable "runtime_identities" {
  type = map(object({
    bindings = list(object({
      ceiling   = string
      namespace = string
    }))
    ci_origins = list(string)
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
