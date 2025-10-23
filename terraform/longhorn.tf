# Longhorn Storage System

resource "helm_release" "longhorn" {
  name             = "longhorn"
  namespace        = "longhorn-system"
  repository       = "https://charts.longhorn.io"
  chart            = "longhorn"
  version          = "1.10.0"
  create_namespace = false

  values = [file("${path.module}/values/longhorn-values.yaml")]

  depends_on = [kubernetes_namespace.longhorn_system]
}

# Longhorn UI LoadBalancer Service
resource "kubernetes_service" "longhorn_lb" {
  metadata {
    name      = "longhorn-frontend-lb"
    namespace = "longhorn-system"
  }

  spec {
    type = "LoadBalancer"

    port {
      port        = 80
      target_port = 8000
    }

    selector = {
      app = "longhorn-ui"
    }
  }

  depends_on = [helm_release.longhorn]
}

# Outputs
output "longhorn_ui_service" {
  description = "Longhorn UI LoadBalancer service name"
  value       = kubernetes_service.longhorn_lb.metadata[0].name
}
