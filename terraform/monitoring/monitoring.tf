# Monitoring Stack - Prometheus and Grafana
resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "prometheus" {
  name             = "prometheus"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "prometheus"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/prometheus-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}

# PersistentVolumeClaim for Grafana - binds to existing PV
resource "kubernetes_persistent_volume_claim_v1" "grafana" {
  metadata {
    name      = "grafana-pvc"
    namespace = "monitoring"
  }

  spec {
    access_modes = ["ReadWriteOnce"]
    
    resources {
      requests = {
        storage = "10Gi"
      }
    }
    
    # Explicitly bind to the PV by name
    volume_name = "pvc-d8308e73-74df-4c34-ab3c-dd5a62a3c78f"
  }

  depends_on = [kubernetes_namespace.monitoring]
}

resource "helm_release" "grafana" {
  name             = "grafana"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "grafana"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/grafana-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring, helm_release.prometheus, kubernetes_persistent_volume_claim_v1.grafana]
}

# Grafana Ingress
resource "kubernetes_ingress_v1" "grafana" {
  metadata {
    name      = "grafana-ingress"
    namespace = "monitoring"
    annotations = {
      "cert-manager.io/cluster-issuer"      = "letsencrypt-dns"
      "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"

    tls {
      hosts       = ["grafana.sdu.software"]
      secret_name = "grafana-tls-cert"
    }

    rule {
      host = "grafana.sdu.software"
      http {
        path {
          path     = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "grafana"
              port {
                number = 3000
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.grafana]
}

# Prometheus Ingress
resource "kubernetes_ingress_v1" "prometheus" {
  metadata {
    name      = "prometheus-ingress"
    namespace = "monitoring"
    annotations = {
      "cert-manager.io/cluster-issuer"      = "letsencrypt-dns"
      "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"

    tls {
      hosts       = ["prometheus.sdu.software"]
      secret_name = "prometheus-tls-cert"
    }

    rule {
      host = "prometheus.sdu.software"
      http {
        path {
          path     = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "prometheus-server"
              port {
                number = 9090
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.prometheus]
}


# Logging Stack - Loki and Promtail
resource "helm_release" "loki" {
  name             = "loki"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "loki"
  version          = "6.6.2"
  create_namespace = false
  timeout          = 600

  values = [file("${path.module}/values/loki-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}

resource "helm_release" "promtail" {
  name             = "promtail"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "promtail"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/promtail-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring, helm_release.loki]
}

# Metrics Server - for kubectl top and HPA
resource "helm_release" "metrics_server" {
  name             = "metrics-server"
  namespace        = "kube-system"
  repository       = "https://kubernetes-sigs.github.io/metrics-server/"
  chart            = "metrics-server"
  create_namespace = false
  timeout          = 300

  set {
    name  = "args"
    value = "{--kubelet-insecure-tls,--kubelet-preferred-address-types=InternalIP,--secure-port=4443}"
  }

  set {
    name  = "hostNetwork.enabled"
    value = "true"
  }

  set {
    name  = "containerPort"
    value = "4443"
  }
}
