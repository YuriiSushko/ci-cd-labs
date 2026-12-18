terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# Only the two environment proxies join the edge on this network.
resource "docker_network" "edge" {
  name = "lab-05-edge"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27.5-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name  = "edge"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.edge.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      envs = ["integration", "prod"]
    })
  }
}
