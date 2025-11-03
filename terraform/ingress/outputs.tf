# Outputs
output "nginx_ingress_http_nodeport" {
  description = "NGINX Ingress HTTP NodePort"
  value       = "30080"
}

output "nginx_ingress_https_nodeport" {
  description = "NGINX Ingress HTTPS NodePort"
  value       = "30443"
}

output "ingress_instructions" {
  description = "Instructions for accessing services via ingress"
  value       = <<-EOT
    NGINX Ingress Controller is deployed with NodePort service.
    
    HTTP:  http://<node-ip>:30080
    HTTPS: https://<node-ip>:30443
    
    Configure your DNS to point *.sdu.software to any cluster node IP.
    
    To get your node IPs, run:
    kubectl get nodes -o wide
    
    The wildcard certificate will be automatically managed by cert-manager.
  EOT
}
