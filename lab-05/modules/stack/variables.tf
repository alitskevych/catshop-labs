variable "env_name" {
  description = "integration or prod. Prefixes every name: both environments share one Docker engine."
  type        = string
}

variable "image" {
  description = "The application image, by digest: ghcr.io/owner/name@sha256:<64 hex>."
  type        = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "Deploy by digest (…@sha256:<64 hex>), never by tag."
  }
}

variable "replicas" {
  description = "Application copies behind this environment's proxy."
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 2
    error_message = "At least two copies."
  }
}

variable "edge_network" {
  description = "The network the edge root owns; the proxy joins it so the edge can reach it by name."
  type        = string
}

variable "db_password" {
  description = "From the GitHub environment secret DB_PASSWORD. Letters and digits only: it goes into a URL."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[A-Za-z0-9]{16,}$", var.db_password))
    error_message = "DB_PASSWORD must be set, 16+ letters and digits."
  }
}

variable "app_secret" {
  description = "From the GitHub environment secret APP_SECRET."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.app_secret) > 0
    error_message = "APP_SECRET is empty: the environment secret is missing or misspelled."
  }
}

variable "cat_greeting" {
  description = "From the GitHub environment variable CAT_GREETING."
  type        = string

  validation {
    condition     = length(var.cat_greeting) > 0
    error_message = "CAT_GREETING is empty: the environment variable is missing or misspelled."
  }
}

variable "log_level" {
  type = string
}

variable "cats_per_page" {
  type = number
}
