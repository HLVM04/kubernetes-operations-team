# Main Terraform Configuration
# This file serves as the entry point for the Terraform configuration.
# Resources are organized into separate files:
#
# - namespaces.tf  : Kubernetes namespaces and related outputs
# - longhorn.tf    : Longhorn storage system, service, and outputs
# - monitoring.tf  : Prometheus, Grafana, services, and outputs + Loki and Promtail
# - minecraft.tf   : Minecraft server deployment, PVC, and service
# - providers.tf   : Provider configurations
# - variables.tf   : Input variables
#
# Ingress (NGINX + cert-manager) is in: ingress/ subdirectory

