# Ingress Configuration - NGINX Ingress Controller and cert-manager

# Create ingress-nginx namespace
resource "kubernetes_namespace" "ingress_nginx" {
  metadata {
    name = "ingress-nginx"
  }
}

# Deploy NGINX Ingress Controller
resource "helm_release" "nginx_ingress" {
  name             = "ingress-nginx"
  namespace        = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = "4.11.3"
  create_namespace = false
  timeout          = 600

  # Use host network to bind directly to ports 80 and 443
  set {
    name  = "controller.hostNetwork"
    value = "true"
  }

  set {
    name  = "controller.service.type"
    value = "ClusterIP"
  }

  # Use DaemonSet to ensure one ingress controller per node
  set {
    name  = "controller.kind"
    value = "DaemonSet"
  }

  # Enable metrics for Prometheus
  set {
    name  = "controller.metrics.enabled"
    value = "true"
  }

  set {
    name  = "controller.metrics.serviceMonitor.enabled"
    value = "false"
  }

  depends_on = [kubernetes_namespace.ingress_nginx]
}

# Create cert-manager namespace
resource "kubernetes_namespace" "cert_manager" {
  metadata {
    name = "cert-manager"
  }
}

# Create proxy credentials secret for cert-manager
resource "kubernetes_secret" "proxy_credentials" {
  metadata {
    name      = "proxy-credentials"
    namespace = "cert-manager"
  }

  data = {
    http_proxy  = var.proxy_url
    https_proxy = var.proxy_url
    no_proxy    = var.proxy_no_proxy
  }

  type = "Opaque"

  depends_on = [kubernetes_namespace.cert_manager]
}

# Deploy cert-manager for certificate management
resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  namespace        = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = "v1.16.1"
  create_namespace = false
  timeout          = 600

  # Install CRDs
  set {
    name  = "crds.enabled"
    value = "true"
  }

  # Configure proxy for cert-manager controller
  set {
    name  = "extraEnv[0].name"
    value = "HTTP_PROXY"
  }
  set {
    name  = "extraEnv[0].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "extraEnv[0].valueFrom.secretKeyRef.key"
    value = "http_proxy"
  }

  set {
    name  = "extraEnv[1].name"
    value = "HTTPS_PROXY"
  }
  set {
    name  = "extraEnv[1].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "extraEnv[1].valueFrom.secretKeyRef.key"
    value = "https_proxy"
  }

  set {
    name  = "extraEnv[2].name"
    value = "NO_PROXY"
  }
  set {
    name  = "extraEnv[2].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "extraEnv[2].valueFrom.secretKeyRef.key"
    value = "no_proxy"
  }

  # Configure proxy for cainjector
  set {
    name  = "cainjector.extraEnv[0].name"
    value = "HTTP_PROXY"
  }
  set {
    name  = "cainjector.extraEnv[0].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "cainjector.extraEnv[0].valueFrom.secretKeyRef.key"
    value = "http_proxy"
  }

  set {
    name  = "cainjector.extraEnv[1].name"
    value = "HTTPS_PROXY"
  }
  set {
    name  = "cainjector.extraEnv[1].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "cainjector.extraEnv[1].valueFrom.secretKeyRef.key"
    value = "https_proxy"
  }

  set {
    name  = "cainjector.extraEnv[2].name"
    value = "NO_PROXY"
  }
  set {
    name  = "cainjector.extraEnv[2].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "cainjector.extraEnv[2].valueFrom.secretKeyRef.key"
    value = "no_proxy"
  }

  # Configure proxy for webhook
  set {
    name  = "webhook.extraEnv[0].name"
    value = "HTTP_PROXY"
  }
  set {
    name  = "webhook.extraEnv[0].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "webhook.extraEnv[0].valueFrom.secretKeyRef.key"
    value = "http_proxy"
  }

  set {
    name  = "webhook.extraEnv[1].name"
    value = "HTTPS_PROXY"
  }
  set {
    name  = "webhook.extraEnv[1].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "webhook.extraEnv[1].valueFrom.secretKeyRef.key"
    value = "https_proxy"
  }

  set {
    name  = "webhook.extraEnv[2].name"
    value = "NO_PROXY"
  }
  set {
    name  = "webhook.extraEnv[2].valueFrom.secretKeyRef.name"
    value = "proxy-credentials"
  }
  set {
    name  = "webhook.extraEnv[2].valueFrom.secretKeyRef.key"
    value = "no_proxy"
  }

  depends_on = [
    kubernetes_namespace.cert_manager,
    kubernetes_secret.proxy_credentials
  ]
}

# Create a Secret for DNS provider credentials (Cloudflare example)
# Replace with your DNS provider's credentials
resource "kubernetes_secret" "cloudflare_api_token" {
  metadata {
    name      = "cloudflare-api-token-secret"
    namespace = "cert-manager"
  }

  data = {
    api-token = var.cloudflare_api_token
  }

  type = "Opaque"

  depends_on = [kubernetes_namespace.cert_manager]
}

# Create ClusterIssuer for Let's Encrypt with DNS challenge
resource "kubernetes_manifest" "letsencrypt_dns_issuer" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata = {
      name = "letsencrypt-dns"
    }
    spec = {
      acme = {
        server = "https://acme-v02.api.letsencrypt.org/directory"
        email  = var.letsencrypt_email
        privateKeySecretRef = {
          name = "letsencrypt-dns-private-key"
        }
        solvers = [
          {
            dns01 = {
              cloudflare = {
                apiTokenSecretRef = {
                  name = "cloudflare-api-token-secret"
                  key  = "api-token"
                }
              }
            }
            selector = {
              dnsZones = [
                "sdu.software"
              ]
            }
          }
        ]
      }
    }
  }

  depends_on = [
    helm_release.cert_manager,
    kubernetes_secret.cloudflare_api_token
  ]
}

# Create ClusterIssuer for Let's Encrypt Staging (for testing)
resource "kubernetes_manifest" "letsencrypt_dns_staging_issuer" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata = {
      name = "letsencrypt-dns-staging"
    }
    spec = {
      acme = {
        server = "https://acme-staging-v02.api.letsencrypt.org/directory"
        email  = var.letsencrypt_email
        privateKeySecretRef = {
          name = "letsencrypt-dns-staging-private-key"
        }
        solvers = [
          {
            dns01 = {
              cloudflare = {
                apiTokenSecretRef = {
                  name = "cloudflare-api-token-secret"
                  key  = "api-token"
                }
              }
            }
            selector = {
              dnsZones = [
                "sdu.software"
              ]
            }
          }
        ]
      }
    }
  }

  depends_on = [
    helm_release.cert_manager,
    kubernetes_secret.cloudflare_api_token
  ]
}

# Create wildcard certificate for *.sdu.software
resource "kubernetes_manifest" "wildcard_certificate" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "Certificate"
    metadata = {
      name      = "sdu-software-wildcard"
      namespace = "ingress-nginx"
    }
    spec = {
      secretName = "sdu-software-wildcard-tls"
      issuerRef = {
        name = "letsencrypt-dns"
        kind = "ClusterIssuer"
      }
      dnsNames = [
        "*.sdu.software",
        "sdu.software"
      ]
    }
  }

  depends_on = [
    kubernetes_manifest.letsencrypt_dns_issuer,
    kubernetes_namespace.ingress_nginx
  ]
}
