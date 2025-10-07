# cilium in kube-system, version 1.18.1
resource "helm_release" "cilium" {
  name       = "cilium"
  namespace  = "kube-system"
  repository = "https://helm.cilium.io/"
  chart      = "cilium"
  version    = "1.18.1"

  create_namespace = false

  # Keep values in a file; create an empty file initially if unsure.
  values = [file("${path.module}/values/cilium-values.yaml")]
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
}

# kube-prometheus-stack in monitoring, version 77.12.0 (app v0.85.0)
resource "helm_release" "monitoring" {
  name             = "monitoring"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "77.12.0"
  create_namespace = false
  timeout          = 300
  cleanup_on_fail  = true
  atomic           = true

  values = [file("${path.module}/values/monitoring-values.yaml")]
}

# Cilium Network Policy to allow Prometheus to scrape node-exporter
resource "kubernetes_manifest" "cilium_allow_monitoring" {
  manifest = yamldecode(file("${path.module}/manifests/cilium-allow-monitoring.yaml"))

  depends_on = [
    helm_release.monitoring
  ]
}