# Ingress Module

This directory contains the Terraform configuration for NGINX Ingress Controller and cert-manager with Let's Encrypt TLS certificates.

## Overview

- **NGINX Ingress Controller**: Routes HTTP/HTTPS traffic to Kubernetes services
- **cert-manager**: Automatically manages TLS certificates using Let's Encrypt
- **Wildcard Certificate**: `*.sdu.software` for all subdomains
- **DNS Challenge**: Uses DNS-01 challenge for internal networks

