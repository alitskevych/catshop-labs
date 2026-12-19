output "proxy_name" {
  value = docker_container.proxy.name
}

output "digest" {
  value = local.digest
}
