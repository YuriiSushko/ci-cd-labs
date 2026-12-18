variable "env" {
  type = string
}

variable "replicas" {
  type    = number
  default = 2
}

variable "image" {
  type = string

  validation {
    condition     = can(regex("^ghcr[.]io/[^@ :]+@sha256:[0-9a-f]{64}$", var.image))
    error_message = "Supply the GHCR image by digest, e.g. ghcr.io/owner/app@sha256:<64 hex digits>."
  }
}

variable "db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.db_password) > 0
    error_message = "Set DB_PASSWORD in this GitHub environment."
  }
}

variable "app_secret" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.app_secret) > 0
    error_message = "Set APP_SECRET in this GitHub environment."
  }
}

variable "cat_greeting" {
  type = string

  validation {
    condition     = trimspace(var.cat_greeting) != ""
    error_message = "Set CAT_GREETING in this GitHub environment."
  }
}
