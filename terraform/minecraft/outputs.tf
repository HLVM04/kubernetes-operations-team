output "minecraft_service" {
  description = "Minecraft service details"
  value = {
    name         = kubernetes_service_v1.minecraft.metadata[0].name
    namespace    = kubernetes_service_v1.minecraft.metadata[0].namespace
    type         = kubernetes_service_v1.minecraft.spec[0].type
    ports        = kubernetes_service_v1.minecraft.spec[0].port
  }
}
