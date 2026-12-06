locals {
  network_name = "visit-net"
  app_src      = "${path.module}/app"
  # Rebuild the image only when its sources change.
  app_hash = sha1(join("", [for f in ["Dockerfile", "app.py", "requirements.txt"] : filesha1("${local.app_src}/${f}")]))
}

resource "docker_network" "app" {
  name = local.network_name
}

# Named volume: holds Redis's append-only file so data outlives the container.
resource "docker_volume" "redis_data" {
  name = "redis-data"
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name = "visit-app:latest"
  build {
    context      = local.app_src
    build_args   = var.build_args
    network_mode = var.build_network_mode
  }
  triggers = {
    src_hash = local.app_hash
  }
  keep_locally = true
}

resource "docker_container" "redis" {
  name    = "redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"
  # AOF persistence: fsync every second, replay on restart.
  command = ["redis-server", "--appendonly", "yes", "--appendfsync", "everysec"]

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["redis"]
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "5s"
    timeout  = "3s"
    retries  = 5
  }
  # No ports published: Redis is reachable only on the private network.
}

resource "docker_container" "app" {
  name    = "app"
  image   = docker_image.app.image_id
  restart = "unless-stopped"
  env     = ["REDIS_HOST=redis"]

  networks_advanced {
    name = docker_network.app.name
  }

  ports {
    internal = 5000
    external = var.host_port
    ip       = "127.0.0.1"
  }

  depends_on = [docker_container.redis]
}
