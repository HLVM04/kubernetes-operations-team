# Kubernetes Namespaces

resource "kubernetes_namespace" "longhorn_system" {
  metadata {
    name = "longhorn-system"
  }
}

resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

# Outputs
output "namespaces" {
  description = "Created Kubernetes namespaces"
  value = {
    longhorn   = kubernetes_namespace.longhorn_system.metadata[0].name
    monitoring = kubernetes_namespace.monitoring.metadata[0].name
  }
}
