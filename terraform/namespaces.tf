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

# Note: This namespace is imported from the existing cluster
# To import: terraform import kubernetes_namespace.operations operations
resource "kubernetes_namespace" "operations" {
  metadata {
    name = "operations"
  }
}

# Outputs
output "namespaces" {
  description = "Created Kubernetes namespaces"
  value = {
    longhorn   = kubernetes_namespace.longhorn_system.metadata[0].name
    monitoring = kubernetes_namespace.monitoring.metadata[0].name
    operations = kubernetes_namespace.operations.metadata[0].name
  }
}
