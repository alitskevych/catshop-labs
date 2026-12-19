# Lab 4: the place the application will live, declared instead of clicked.
# A network, a volume, a database, two web copies from one resource, and a
# proxy in front of them. The order is not written anywhere: every reference
# below (network name, volume name, web names) is an edge in Terraform's graph.

terraform {
  required_version = ">= 1.9, < 2.0" # CI runs 1.9.8

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0" # the exact build is pinned in .terraform.lock.hcl
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host # the workflow sets TF_VAR_docker_host; no default that only works here
}

# One network: containers on it find each other by name (the default bridge cannot).
resource "docker_network" "place" {
  name = "catshop-net"
}

# ── database ────────────────────────────────────────────────────────────────

resource "docker_volume" "db" {
  name = "catshop-db"
}

# Nobody types or sees this password. It still ends up in the state in plaintext.
resource "random_password" "db" {
  length  = 32
  special = false
}

resource "docker_image" "db" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "db"
  image   = docker_image.db.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.place.name
  }
  # No ports block: only containers on catshop-net can reach it, by the name "db".
}

# ── web copies ─────────────────────────────────────────────────────────────

resource "docker_image" "web" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# One resource, var.replicas copies: web-0, web-1, ...
resource "docker_container" "web" {
  count    = var.replicas
  name     = "web-${count.index}"
  hostname = "web-${count.index}" # what /whoami answers with
  image    = docker_image.web.image_id
  restart  = "unless-stopped"

  upload {
    content = file("${path.module}/web.conf")
    file    = "/etc/nginx/conf.d/default.conf"
  }

  networks_advanced {
    name = docker_network.place.name
  }
}

# ── proxy: the only container with a published port ────────────────────────

resource "docker_container" "proxy" {
  name    = "proxy"
  image   = docker_image.web.image_id
  restart = "unless-stopped"

  # The upstream list comes from the web resource itself, so the copies are
  # created before the proxy, and a change of count re-renders this file.
  upload {
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      web_names = docker_container.web[*].name
    })
    file = "/etc/nginx/conf.d/default.conf"
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  networks_advanced {
    name = docker_network.place.name
  }
}
