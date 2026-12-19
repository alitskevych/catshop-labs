# Set by catshop-cert as TF_VAR_*.
variable "docker_host" {
  type = string
}

variable "port" {
  type = number
}

variable "bind_ip" {
  type    = string
  default = "127.0.0.1"
}

variable "public_url" {
  type    = string
  default = ""
}

variable "environments" {
  description = "One route per environment: /<name>/ goes to lab05-<name>-proxy."
  type        = list(string)
  default     = ["integration", "prod"]
}
