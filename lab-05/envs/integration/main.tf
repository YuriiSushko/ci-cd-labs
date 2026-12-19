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

  # The workflow supplies DOCKER_REGISTRY_USER and DOCKER_REGISTRY_PASS.
  registry_auth {
    address = "ghcr.io"
  }
}

module "stack" {
  source = "../../modules/stack"

  env          = "integration"
  image        = var.image
  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting
}
