# Create the MetalLB namespace
resource "kubernetes_namespace" "metallb_system" {
  metadata {
    name = var.metallb_namespace
    
    labels = {
      # Pod Security Standards for privileged workloads
      "pod-security.kubernetes.io/enforce" = "privileged"
      "pod-security.kubernetes.io/audit"   = "privileged"
      "pod-security.kubernetes.io/warn"    = "privileged"
    }
  }
}

# Install MetalLB using Helm chart
resource "helm_release" "metallb" {
  name       = "metallb"
  repository = "https://metallb.github.io/metallb"
  chart      = "metallb"
  version    = var.metallb_chart_version
  namespace  = kubernetes_namespace.metallb_system.metadata[0].name

  # Wait for all resources to be ready
  wait             = true
  wait_for_jobs    = true
  timeout          = 600
  create_namespace = false

  depends_on = [kubernetes_namespace.metallb_system]
}

# Wait for CRDs to be fully registered
resource "time_sleep" "wait_for_crds" {
  depends_on      = [helm_release.metallb]
  create_duration = "30s"
}