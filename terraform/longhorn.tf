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

# Longhorn UI Service (ClusterIP for internal routing)
resource "kubernetes_service" "longhorn_ui" {
  metadata {
    name      = "longhorn-frontend"
    namespace = "longhorn-system"
  }

  spec {
    type = "ClusterIP"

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

# Longhorn UI Ingress
resource "kubernetes_ingress_v1" "longhorn" {
  metadata {
    name      = "longhorn-ingress"
    namespace = "longhorn-system"
    annotations = {
      "cert-manager.io/cluster-issuer"      = "letsencrypt-dns"
      "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"

    tls {
      hosts       = ["longhorn.sdu.software"]
      secret_name = "longhorn-tls-cert"
    }

    rule {
      host = "longhorn.sdu.software"
      http {
        path {
          path     = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "longhorn-frontend"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [kubernetes_service.longhorn_ui]
}

# Outputs
output "longhorn_ui_url" {
  description = "Longhorn UI URL"
  value       = "https://longhorn.sdu.software"
}
