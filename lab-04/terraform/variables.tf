# The first three names are fixed by the course: the workflow sets them as TF_VAR_*.

variable "docker_host" {
  description = "The Docker engine to talk to, e.g. ssh://... in CI or unix:///... locally."
  type        = string
}

variable "port" {
  description = "Host port the proxy publishes."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address the proxy's port binds to. Never 0.0.0.0 on a shared server."
  type        = string
  default     = "127.0.0.1"
}

# Not in the lab text: the pipeline sets TF_VAR_public_url to https://grizik.tech/<login>/
# and probes output "url" from the runner, so the output must be the public address.
variable "public_url" {
  description = "Public address of the stack. Empty means a local run: http://localhost:<port>."
  type        = string
  default     = ""
}

variable "replicas" {
  description = "How many web copies sit behind the proxy."
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 2
    error_message = "At least two copies: with one, a stopped copy is an outage."
  }
}
