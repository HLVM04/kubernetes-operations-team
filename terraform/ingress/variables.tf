variable "kubeconfig_path" {
  type        = string
  description = "Path to kubeconfig for this cluster"
  default     = "../kubeconfig.yaml"
}

variable "letsencrypt_email" {
  type        = string
  description = "Email address for Let's Encrypt certificate notifications"
  default     = "hjmog24@student.sdu.dk"
}

variable "cloudflare_api_token" {
  type        = string
  description = "Cloudflare API token for DNS challenge (cert-manager)"
  sensitive   = true
  default     = "YqLRGPPUDJ1SR0cy7YJclUBC7N5K1Y1T7Z0mnsJL"
}

variable "proxy_url" {
  type        = string
  description = "HTTP/HTTPS proxy URL for cert-manager to reach external APIs (e.g., http://user:pass@proxy-host:3128)"
  default     = "http://proxyuser:ProxyPass123@ddns.hlvm.dk:3128"
}

variable "proxy_no_proxy" {
  type        = string
  description = "Comma-separated list of hosts/CIDRs that should bypass the proxy"
  default     = "127.0.0.1,localhost,.svc,.svc.cluster.local,.cluster.local,10.43.0.0/16,10.42.0.0/16,kubernetes,kubernetes.default,kubernetes.default.svc,kubernetes.default.svc.cluster.local"
}
