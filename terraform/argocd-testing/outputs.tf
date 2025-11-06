output "argocd_url" {
  description = "Argo CD Server URL"
  value       = "https://argocd.sdu.software"
}

output "argocd_namespace" {
  description = "Argo CD namespace"
  value       = kubernetes_namespace.argocd.metadata[0].name
}
