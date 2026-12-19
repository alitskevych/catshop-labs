output "url" {
  value = "${var.public_url != "" ? var.public_url : "http://localhost:8080/"}integration/"
}

output "digest" {
  value = module.stack.digest
}
