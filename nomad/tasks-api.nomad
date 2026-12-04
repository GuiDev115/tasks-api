job "tasks-api" {
  datacenters = ["dc1"]
  type        = "service"

  group "web" {
    count = 2

    network {
      port "http" {
        to = 8080
      }
    }

    service {
      name = "tasks-api"
      port = "http"

      check {
        type     = "http"
        path     = "/api/tasks"
        interval = "10s"
        timeout  = "3s"
      }
    }

    task "tasks-api" {
      driver = "docker"

      config {
        image = "ghcr.io/guidev115/tasks-api:latest"
        ports = ["http"]
      }

      env {
        APP_ENV       = "production"
        APP_DEBUG     = "false"
        DB_CONNECTION = "sqlite"
        DB_DATABASE   = "/alloc/data/database.sqlite"
      }

      template {
        data        = <<EOH
APP_KEY="{{ key "tasks-api/app-key" }}"
EOH
        destination = "secrets/app.env"
        env         = true
      }

      resources {
        cpu    = 256
        memory = 256
      }
    }

    volume "sqlite-data" {
      type   = "host"
      source = "tasks-sqlite"
    }
  }
}
