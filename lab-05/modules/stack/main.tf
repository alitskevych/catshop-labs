# One environment: its own network, its own Postgres, N application copies
# from one resource, and a proxy that is the only part the edge can reach.

locals {
  prefix = "lab05-${var.env_name}"
  digest = split("@", var.image)[1] # sha256:…, shown by /version
}

# Only this environment's containers are on it: the other environment's
# application cannot resolve this database's name.
resource "docker_network" "env" {
  name = local.prefix
}

# ── database ────────────────────────────────────────────────────────────────

resource "docker_volume" "db" {
  name = "${local.prefix}-db"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true # the other environment uses the same image on this engine
}

resource "docker_container" "db" {
  name    = "${local.prefix}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.env.name
  }
}

# ── application copies ─────────────────────────────────────────────────────

resource "docker_image" "app" {
  name         = var.image # by digest: the same bytes integration ran
  keep_locally = true      # prod may still be running it when integration moves on
}

resource "docker_container" "app" {
  count    = var.replicas
  name     = "${local.prefix}-app-${count.index}"
  hostname = "${local.prefix}-app-${count.index}" # /whoami answers with this
  image    = docker_image.app.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.env_name}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=postgresql://catshop:${var.db_password}@${docker_container.db.name}:5432/catshop",
    "IMAGE_DIGEST=${local.digest}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }
}

# ── proxy: in this environment's network and in the edge's ────────────────

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy" # the name the edge routes to
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      app_names = docker_container.app[*].name
    })
    file = "/etc/nginx/conf.d/default.conf"
  }

  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name = var.edge_network
  }

  # nginx resolves the upstream names once, at start. New app containers get
  # new addresses, so the proxy is recreated with them.
  lifecycle {
    replace_triggered_by = [docker_container.app]
  }
}
