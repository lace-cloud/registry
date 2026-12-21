variable "policies" {
  type = list(object({
    groups = list(object({
      name = string
      id   = string
      read = object({
        name = string
        id   = string
      })
    }))
    resource = object({
      kind         = string
      zoneId       = optional(string)
      bucket       = optional(string)
      jurisdiction = optional(string)
    })
  }))
}
