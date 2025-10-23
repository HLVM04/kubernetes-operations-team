terraform {
  required_version = ">= 1.5.0"
  
  # Remote state backend - stores state in Kubernetes
  # This allows team collaboration without state conflicts
  backend "kubernetes" {
    secret_suffix           = "state"
    config_path             = "kubeconfig.yaml"
    namespace               = "default"
    insecure                = true  # Matches the insecure-skip-tls-verify in kubeconfig
  }
  
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.33"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig_path
}

provider "helm" {
  kubernetes {
    config_path = var.kubeconfig_path
  }
}