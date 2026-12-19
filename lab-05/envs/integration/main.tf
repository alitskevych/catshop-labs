# The integration environment: this root's only job is to say which values integration gets.
# Its own folder means its own state, and a destroy here cannot reach the other.

terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0" # exact build pinned in .terraform.lock.hcl
    }
  }
}

provider "docker" {
  host = var.docker_host
}

module "stack" {
  source = "../../modules/stack"

  env_name     = "integration"
  image        = var.image
  edge_network = var.edge_network

  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting

  log_level     = var.log_level
  cats_per_page = var.cats_per_page
}
