resource "kubernetes_namespace" "longhorn_system" {
  metadata {
    name = "longhorn-system"
  }
}

# Create monitoring namespace
resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

# longhorn in longhorn-system, version 1.10.0 (app v1.10.0)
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

# kube-prometheus-stack in monitoring namespace
# Includes Prometheus, Grafana, Alertmanager, and node-exporter
resource "helm_release" "kube_prometheus_stack" {
  name             = "monitoring"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "77.12.0"
  create_namespace = false
  timeout          = 300

  values = [file("${path.module}/values/monitoring-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}


