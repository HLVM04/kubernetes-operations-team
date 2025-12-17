# Longhorn Storage System

resource "helm_release" "longhorn" {
  name             = "longhorn"
  namespace        = "longhorn-system"
  repository       = "https://charts.longhorn.io"
  chart            = "longhorn"
  version          = "1.10.0"
  create_namespace = true

  values = [file("${path.module}/values/longhorn-values.yaml")]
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

  depends_on = [helm_release.longhorn]
}