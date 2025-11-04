terraform {
  required_version = ">= 1.5.0"
  
  backend "kubernetes" {
    secret_suffix           = "monitoring-state"
    config_path             = "../kubeconfig.yaml"
    namespace               = "default"
    insecure                = true  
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