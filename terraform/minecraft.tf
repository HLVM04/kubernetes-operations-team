# Minecraft Server Configuration

# PersistentVolumeClaim for Minecraft data
resource "kubernetes_persistent_volume_claim_v1" "minecraft" {
  metadata {
    name      = "minecraft-pvc"
    namespace = kubernetes_namespace.operations.metadata[0].name
    labels = {
      app = "minecraft"
    }
  }

  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        storage = "20Gi"
      }
    }
  }
}

# Minecraft Server Deployment
resource "kubernetes_deployment_v1" "minecraft" {
  metadata {
    name      = "minecraft-server"
    namespace = kubernetes_namespace.operations.metadata[0].name
    labels = {
      app = "minecraft"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "minecraft"
      }
    }

    template {
      metadata {
        labels = {
          app = "minecraft"
        }
      }

      spec {
        host_network = true

        container {
          name  = "minecraft"
          image = "itzg/minecraft-server:latest"

          port {
            container_port = 25565
          }

          port {
            container_port = 25575
          }

          env {
            name  = "EULA"
            value = "TRUE"
          }

          env {
            name  = "TYPE"
            value = "MODRINTH"
          }

          env {
            name  = "MODRINTH_MODPACK"
            value = "https://modrinth.com/modpack/fabulously-optimized/version/11.0.0-alpha.2"
          }

          env {
            name  = "RCON_PASSWORD"
            value = "secret_rcon_password_minecraft_lol!"
          }

          env {
            name  = "ENABLE_RCON"
            value = "TRUE"
          }

          volume_mount {
            name       = "minecraft-data"
            mount_path = "/data"
          }

          resources {
            requests = {
              memory = "4Gi"
              cpu    = "2000m"
            }
            limits = {
              memory = "10Gi"
              cpu    = "4000m"
            }
          }
        }

        volume {
          name = "minecraft-data"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.minecraft.metadata[0].name
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_persistent_volume_claim_v1.minecraft
  ]
}

# Minecraft Service (LoadBalancer)
resource "kubernetes_service_v1" "minecraft" {
  metadata {
    name      = "minecraft-service"
    namespace = kubernetes_namespace.operations.metadata[0].name
    labels = {
      app = "minecraft"
    }
  }

  spec {
    type = "LoadBalancer"

    selector = {
      app = "minecraft"
    }

    port {
      name        = "minecraft"
      port        = 25565
      target_port = 25565
    }

    port {
      name        = "rcon"
      port        = 25575
      target_port = 25575
    }
  }
}

# Outputs
output "minecraft_service" {
  description = "Minecraft service details"
  value = {
    name         = kubernetes_service_v1.minecraft.metadata[0].name
    namespace    = kubernetes_service_v1.minecraft.metadata[0].namespace
    type         = kubernetes_service_v1.minecraft.spec[0].type
    ports        = kubernetes_service_v1.minecraft.spec[0].port
  }
}
