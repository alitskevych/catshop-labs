# The front door: the one published port, the shared network, and the routes.
# Its own state, because it belongs to neither environment: destroying
# integration must not take production's front door with it.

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

# Each environment's proxy joins this network; apps and databases never do.
resource "docker_network" "edge" {
  name = "lab05-edge"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name    = "lab05-edge"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      environments = var.environments
    })
    file = "/etc/nginx/conf.d/default.conf"
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip # loopback only: Caddy is the public side
  }

  networks_advanced {
    name = docker_network.edge.name
  }
}
