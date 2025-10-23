# Monitoring Stack - Prometheus and Grafana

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

resource "helm_release" "grafana" {
  name             = "grafana"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "grafana"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/grafana-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring, helm_release.prometheus]
}

# Grafana NodePort Service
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
      "app.kubernetes.io/name"     = "grafana"
      "app.kubernetes.io/instance" = "grafana"
    }
  }

  depends_on = [helm_release.grafana]
}

# Outputs
output "grafana_nodeport_url" {
  description = "Grafana NodePort access URL"
  value       = "http://<node-ip>:30301"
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
