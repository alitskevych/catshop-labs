# Set by catshop-cert as TF_VAR_*.
variable "docker_host" {
  type = string
}

variable "public_url" {
  description = "https://grizik.tech/<login>/ in CI; empty locally."
  type        = string
  default     = ""
}

# Set by the workflow: the one digest the resolve job decided.
variable "image" {
  type = string
}

variable "edge_network" {
  description = "Must match the network the edge root creates."
  type        = string
  default     = "lab05-edge"
}

# From the GitHub environment this job claims: same names, different values.
variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" {
  type = string
}

# Not secret: committed per environment in terraform.tfvars, so a change is a diff.
variable "log_level" {
  type = string
}

variable "cats_per_page" {
  type = number
}
