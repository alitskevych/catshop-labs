output "url" {
  value = var.public_url != "" ? var.public_url : "http://localhost:${var.port}/"
}
