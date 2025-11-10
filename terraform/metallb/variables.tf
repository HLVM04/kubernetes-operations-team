variable "kubeconfig_path" {
  description = "Path to kubeconfig file"
  type        = string
  default     = "../kubeconfig.yaml"
}

variable "metallb_namespace" {
  description = "Namespace for MetalLB installation"
  type        = string
  default     = "metallb-system"
}

variable "metallb_chart_version" {
  description = "Version of MetalLB Helm chart to install"
  type        = string
  default     = "0.14.9"
}

variable "metallb_ip_ranges" {
  description = "List of IP address ranges for MetalLB LoadBalancer services (e.g. 192.168.1.240-192.168.1.250)"
  type        = list(string)
  
  validation {
    condition     = length(var.metallb_ip_ranges) > 0
    error_message = "At least one IP range must be specified."
  }
}

variable "ipaddresspool_name" {
  description = "Name of the IPAddressPool resource"
  type        = string
  default     = "sdu-pool"
}

variable "l2_advertisement_name" {
  description = "Name of the L2Advertisement resource"
  type        = string
  default     = "sdu-l2-advert"
}