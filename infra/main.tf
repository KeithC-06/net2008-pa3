terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

data "docker_image" "app" {
  name = "net2008-pa3:1.0"
}

resource "docker_image" "debian" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

resource "docker_network" "net" {
  name = "pa3-net"
}

resource "docker_volume" "out" {
  name = "pa3-out"
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = data.docker_image.app.id
  command  = ["/data/access.log", "/out"]
  must_run = false
  restart  = "no"

  networks_advanced {
    name = docker_network.net.name
  }

  mounts {
    type   = "volume"
    source = docker_volume.out.name
    target = "/out"
  }

  mounts {
    type      = "bind"
    source    = abspath("${path.module}/../data")
    target    = "/data"
    read_only = true
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

resource "docker_container" "report" {
  name    = "pa3-report"
  image   = docker_image.debian.image_id
  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.net.name
  }

  ports {
    internal = 80
    external = var.report_port
  }

  mounts {
    type   = "volume"
    source = docker_volume.out.name
    target = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  depends_on = [docker_container.app]
}
