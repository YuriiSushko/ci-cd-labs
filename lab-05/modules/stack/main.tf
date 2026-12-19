terraform {
  required_providers {
    docker = { source = "kreuzwerker/docker" }
  }
}

locals {
  db_user = "marsik"
}

resource "docker_network" "private" {
  name = "${var.env}-net"
}

resource "docker_volume" "data" {
  name = "${var.env}-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27.5-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name  = "${var.env}-db"
  image = docker_image.postgres.image_id

  networks_advanced { name = docker_network.private.name }

  env = [
    "POSTGRES_USER=${local.db_user}",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "app" {
  count = var.replicas

  name     = "${var.env}-app-${count.index}"
  hostname = "${var.env}-app-${count.index}"
  image    = docker_image.app.image_id

  networks_advanced { name = docker_network.private.name }

  env = [
    "APP_ENV=${var.env}",
    "APP_SECRET=${var.app_secret}",
    "CAT_GREETING=${var.cat_greeting}",
    "IMAGE_DIGEST=${split("@", var.image)[1]}",
    "DATABASE_URL=postgresql://${local.db_user}:${replace(urlencode(var.db_password), "+", "%20")}@${docker_container.db.name}:5432/catshop",
  ]
}

resource "docker_container" "proxy" {
  name  = "${var.env}-proxy"
  image = docker_image.nginx.image_id

  networks_advanced { name = docker_network.private.name }
  networks_advanced { name = "lab-05-edge" }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.app[*].name
    })
  }
}
