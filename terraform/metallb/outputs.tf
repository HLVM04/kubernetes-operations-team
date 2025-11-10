#Output variables for MetalLB Terraform module. These outputs provide information about the MetalLB installation and configuration.

output "metallb_namespace" {
  description = "Namespace where MetalLB is installed"
  value       = kubernetes_namespace.metallb_system.metadata[0].name
}

output "metallb_version" {
  description = "Installed MetalLB Helm chart version"
  value       = helm_release.metallb.version
}

output "ip_ranges" {
  description = "Configured IP address ranges for LoadBalancer services"
  value       = var.metallb_ip_ranges
}

output "ipaddresspool_name" {
  description = "Name of the IPAddressPool"
  value       = var.ipaddresspool_name
}

output "verification_commands" {
  description = "Commands to verify MetalLB installation"
  value = <<-EOT
    # Check MetalLB pods
    kubectl get pods -n ${var.metallb_namespace}
    
    # Check IP address pool
    kubectl get ipaddresspool -n ${var.metallb_namespace}
    kubectl describe ipaddresspool ${var.ipaddresspool_name} -n ${var.metallb_namespace}
    
    # Check L2 advertisement
    kubectl get l2advertisement -n ${var.metallb_namespace}
    
    # Test with a LoadBalancer service
    kubectl create deployment test-nginx --image=nginx
    kubectl expose deployment test-nginx --port=80 --type=LoadBalancer
    kubectl get svc test-nginx -w
  EOT
}