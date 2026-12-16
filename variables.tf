variable "data_protection_backup_policy_data_lake_storages" {
  description = <<EOT
Map of data_protection_backup_policy_data_lake_storages, attributes below
Required:
    - backup_schedule
    - data_protection_backup_vault_id
    - default_retention_duration
    - name
Optional:
    - time_zone
    - retention_rule (block):
        - absolute_criteria (optional)
        - days_of_week (optional)
        - duration (required)
        - months_of_year (optional)
        - name (required)
        - scheduled_backup_times (optional)
        - weeks_of_month (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    backup_schedule                 = list(string)
    data_protection_backup_vault_id = string
    default_retention_duration      = string
    name                            = string
    time_zone                       = optional(string)
    retention_rule = optional(list(object({
      absolute_criteria      = optional(string)
      days_of_week           = optional(set(string))
      duration               = string
      months_of_year         = optional(set(string))
      name                   = string
      scheduled_backup_times = optional(set(string))
      weeks_of_month         = optional(set(string))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        can(regex("^[a-zA-Z][-a-zA-Z0-9]{2,149}$", v.name))
      )
    ])
    error_message = "`name` must be 3 - 150 characters long, contain only letters, numbers and hyphens(-), and cannot start with a number or hyphen."
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.absolute_criteria == null || (contains(["AllBackup", "FirstOfDay", "FirstOfMonth", "FirstOfWeek", "FirstOfYear"], item.absolute_criteria)))])
      )
    ])
    error_message = "must be one of: \"AllBackup\", \"FirstOfDay\", \"FirstOfMonth\", \"FirstOfWeek\", \"FirstOfYear\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.days_of_week == null || (alltrue([for x in item.days_of_week : contains(["Friday", "Monday", "Saturday", "Sunday", "Thursday", "Tuesday", "Wednesday"], x)])))])
      )
    ])
    error_message = "must be one of: \"Friday\", \"Monday\", \"Saturday\", \"Sunday\", \"Thursday\", \"Tuesday\", \"Wednesday\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.months_of_year == null || (alltrue([for x in item.months_of_year : contains(["April", "August", "December", "February", "January", "July", "June", "March", "May", "November", "October", "September"], x)])))])
      )
    ])
    error_message = "must be one of: \"April\", \"August\", \"December\", \"February\", \"January\", \"July\", \"June\", \"March\", \"May\", \"November\", \"October\", \"September\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_data_lake_storages : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.weeks_of_month == null || (alltrue([for x in item.weeks_of_month : contains(["First", "Fourth", "Last", "Second", "Third"], x)])))])
      )
    ])
    error_message = "must be one of: \"First\", \"Fourth\", \"Last\", \"Second\", \"Third\""
  }
  # Note: 13 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

