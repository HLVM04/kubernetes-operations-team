# Main Terraform Configuration
# This file serves as the entry point for the Terraform configuration.
# Resources are organized into separate files in the root directory and subdirectories.
#
# Root Directory Files:
# - providers.tf    : Terraform and Kubernetes provider configuration
# - variables.tf    : Input variables for the root module
# - namespaces.tf   : Kubernetes namespaces and related outputs
#
# Submodules (each with separate Terraform state):
# - ingress/        : NGINX Ingress Controller and cert-manager TLS certificates
# - longhorn/       : Longhorn distributed storage system
# - monitoring/     : Prometheus, Grafana, Loki, and Promtail stack (see import.sh)
# - minecraft/      : Minecraft server deployment
#
# Additional Resources:
# - manifests/      : Additional Kubernetes manifests (Excalidraw, SwingMX, etc.)
# - values/         : Helm chart values configurations for all stacks

