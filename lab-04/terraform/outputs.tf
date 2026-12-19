output "url" {
  description = "Where the stack answers. The pipeline probes /health and /whoami here."
  value       = var.public_url != "" ? var.public_url : "http://localhost:${var.port}/"
}
