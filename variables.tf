variable "private_dns_mx_records" {
  description = <<EOT
Map of private_dns_mx_records, attributes below
Required:
    - private_dns_zone_id
    - ttl
    - record (block):
        - exchange (required)
        - preference (required)
Optional:
    - name
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    private_dns_zone_id = string
    ttl                 = number
    name                = optional(string)
    tags                = optional(map(string))
    record = list(object({
      exchange   = string
      preference = number
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        length(v.record) >= 1
      )
    ])
    error_message = "Each record list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        v.name == null || (length(trimspace(v.name)) > 0)
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        can(regex("^(/[^/]+/[^/]+)+$", v.private_dns_zone_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        alltrue([for item in v.record : (item.preference >= 0 && item.preference <= 65535)])
      )
    ])
    error_message = "must be between 0 and 65535"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        alltrue([for item in v.record : (length(item.exchange) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        v.ttl >= 1 && v.ttl <= 2147483647
      )
    ])
    error_message = "must be between 1 and 2147483647"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_mx_records : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

