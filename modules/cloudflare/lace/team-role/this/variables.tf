variable "policies" {
  type = list(object({
    permission_groups = list(string)
    resources         = map(string)
  }))
}
