output "url" {
  value = "${var.public_url != "" ? var.public_url : "http://localhost:8080/"}prod/"
}

output "digest" {
  value = module.stack.digest
}
