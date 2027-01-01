variable "name" {
  description = "Used for both the script and the policy, so they're easy to match up in the console."
  type        = string
}

variable "script_contents" {
  description = "The script itself, usually read from a file."
  type        = string
}

variable "category_id" {
  description = "Jamf Pro category for both the script and the policy."
  type        = string
}

variable "scope_group_ids" {
  description = "Smart group IDs to scope the policy to, usually one per deployment ring."
  type        = list(string)
}

variable "info" {
  description = "Shown to admins in Jamf Pro when they look at the script."
  type        = string
  default     = null
}

variable "parameter4" {
  description = "Value passed to the script as parameter 4."
  type        = string
  default     = null
}

variable "parameter4_label" {
  description = "What parameter 4 is called in the console."
  type        = string
  default     = null
}

variable "frequency" {
  description = "How often the policy runs on each Mac."
  type        = string
  default     = "Once per computer"
}
