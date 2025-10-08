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

resource "kubernetes_namespace" "longhorn_system" {
  metadata {
    name = "longhorn-system"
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

# Create monitoring namespace
resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

# kube-prometheus-stack in monitoring namespace
# Includes Prometheus, Grafana, Alertmanager, and node-exporter
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "77.12.0"
  create_namespace = false
  timeout          = 180

  values = [file("${path.module}/values/monitoring-values.yaml")]

  depends_on = [kubernetes_namespace.monitoring]
}

# CoreDNS in kube-system namespace
# resource "helm_release" "coredns" {
#   name       = "coredns"
#   namespace  = "kube-system"
#   repository = "https://coredns.github.io/helm"
#   chart      = "coredns"
#   version    = "1.32.0"

#   create_namespace = false

#   values = [
#     yamlencode({
#       service = {
#         clusterIP = "10.43.0.10"
#       }
#       servers = [{
#         zones = [{
#           zone = "."
#         }]
#         port = 53
#         plugins = [
#           { name = "errors" },
#           { name = "health", parameters = "{lameduck 5s}" },
#           { name = "ready" },
#           {
#             name = "kubernetes"
#             parameters = "cluster.local in-addr.arpa ip6.arpa"
#             configBlock = "pods insecure\nfallthrough in-addr.arpa ip6.arpa\nttl 30"
#           },
#           { name = "prometheus", parameters = "0.0.0.0:9153" },
#           { name = "forward", parameters = ". /etc/resolv.conf" },
#           { name = "cache", parameters = "30" },
#           { name = "loop" },
#           { name = "reload" },
#           { name = "loadbalance" }
#         ]
#       }]
#     })
#   ]
# }

# etcd in etcd-system namespace
# resource "kubernetes_namespace" "etcd_system" {
#   metadata {
#     name = "etcd-system"
#   }
# }

# resource "helm_release" "etcd" {
#   name             = "etcd"
#   namespace        = "etcd-system"
#   repository       = "https://charts.bitnami.com/bitnami"
#   chart            = "etcd"
#   version          = "10.5.7"
#   create_namespace = false

#   values = [
#     yamlencode({
#       replicaCount = 3
#       auth = {
#         rbac = {
#           enabled = false
#         }
#       }
#       persistence = {
#         enabled = true
#         size    = "8Gi"
#       }
#       resources = {
#         limits = {
#           cpu    = "500m"
#           memory = "512Mi"
#         }
#         requests = {
#           cpu    = "250m"
#           memory = "256Mi"
#         }
#       }
#     })
#   ]

#   depends_on = [kubernetes_namespace.etcd_system]
# }






