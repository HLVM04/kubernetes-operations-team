# Argo CD - GitOps Continuous Delivery
resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
  }
}

resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "7.7.8"
  create_namespace = false
  timeout          = 600

  values = [file("${path.module}/values/argocd-values.yaml")]

  depends_on = [kubernetes_namespace.argocd]
}

# Argo CD Server Ingress
resource "kubernetes_ingress_v1" "argocd_server" {
  metadata {
    name      = "argocd-server-ingress"
    namespace = "argocd"
    annotations = {
      "cert-manager.io/cluster-issuer"                = "letsencrypt-dns"
      "nginx.ingress.kubernetes.io/ssl-redirect"      = "true"
      "nginx.ingress.kubernetes.io/backend-protocol"  = "HTTPS"
      "nginx.ingress.kubernetes.io/ssl-passthrough"   = "false"
    }
  }

  spec {
    ingress_class_name = "nginx"

    tls {
      hosts       = ["argocd.sdu.software"]
      secret_name = "argocd-tls-cert"
    }

    rule {
      host = "argocd.sdu.software"
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "argocd-server"
              port {
                number = 443
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.argocd]
}

# Argo CD Image Updater
resource "helm_release" "argocd_image_updater" {
  name             = "argocd-image-updater"
  namespace        = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argocd-image-updater"
  version          = "0.11.4"
  create_namespace = false
  timeout          = 300

  depends_on = [helm_release.argocd]
}

