# ----- Namespaces -----
resource "kubernetes_namespace" "longhorn_system" {
  metadata { name = "longhorn-system" }
}

resource "kubernetes_namespace" "monitoring" {
  metadata { name = "monitoring" }
}

# ----- Longhorn (unchanged) -----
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

# ====== NEW: Prometheus (standalone) ======
resource "helm_release" "prometheus" {
  name       = "prometheus"
  namespace  = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  # version = "X.Y.Z"            # optional: pin a version
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/prometheus-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}

# ====== NEW: Grafana (standalone) ======
resource "helm_release" "grafana" {
  name       = "grafana"
  namespace  = "monitoring"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "grafana"
  # version = "X.Y.Z"            # optional: pin a version
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/grafana-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring, helm_release.prometheus]
}

# ----- Longhorn UI LoadBalancer (unchanged) -----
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

# ====== Grafana NodePort (for local access) ======
resource "kubernetes_service" "grafana_nodeport" {
  metadata {
    name      = "grafana-nodeport"
    namespace = "monitoring"
  }

  spec {
    type = "NodePort"

    port {
      port        = 80
      target_port = 3000
      node_port   = 30301
    }

    selector = {
      "app.kubernetes.io/name" = "grafana"
      # If you use the standalone Grafana chart, instance should be "grafana"
      "app.kubernetes.io/instance" = "grafana"
    }
  }

  depends_on = [helm_release.grafana] # or kube_prometheus_stack if you still use it
}


resource "helm_release" "promtail" {
  name       = "promtail"
  namespace  = "monitoring"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "promtail"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/promtail-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring, helm_release.loki]
}

resource "helm_release" "loki" {
  name       = "loki"
  namespace  = "monitoring"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  version    = "6.6.2"
  create_namespace = false
  timeout          = 600

  values = [file("${path.module}/values/loki-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}

