# Terraform Directory Structure

This Terraform workspace is organized into separate modules for better management.

## Main Directory (`terraform/`)

Contains the core infrastructure:

- **namespaces.tf** - Kubernetes namespaces
- **longhorn.tf** - Longhorn distributed storage
- **monitoring.tf** - Prometheus, Grafana, Loki, and Promtail
- **minecraft.tf** - Minecraft server deployment
- **providers.tf** - Terraform and Kubernetes provider configuration
- **variables.tf** - Input variables
- **kubeconfig.yaml** - Kubernetes cluster configuration

## Ingress Module (`terraform/ingress/`)

Separate module for ingress and TLS certificate management:

### Components
- **NGINX Ingress Controller** - HTTP/HTTPS routing
- **cert-manager** - Automatic TLS certificates from Let's Encrypt
- **Wildcard Certificate** - `*.sdu.software` with DNS-01 challenge

### Files
- `main.tf` - Ingress resources
- `providers.tf` - Provider configuration with path to `../kubeconfig.yaml`
- `variables.tf` - Ingress-specific variables
- `outputs.tf` - Output values
- `README.md` - Module documentation
- `SETUP.md` - Detailed setup instructions
- `QUICK-START.md` - Quick reference guide
- `ingress-examples.yaml` - Example ingress resources

### Usage

```bash
# Deploy ingress separately
cd terraform/ingress
terraform init
terraform apply

# Or from root
cd terraform
terraform -chdir=ingress init
terraform -chdir=ingress apply
```

## Why Separate Modules?

1. **Independent Management** - Deploy/update ingress without affecting main infrastructure
2. **Separate State** - Ingress has its own Terraform state
3. **Reusability** - Ingress module can be reused or shared
4. **Clarity** - Clear separation of concerns

## Deployment Order

1. **Main infrastructure first:**
   ```bash
   cd terraform
   terraform init
   terraform apply
   ```

2. **Then ingress (optional):**
   ```bash
   cd terraform/ingress
   terraform init
   terraform apply
   ```

## DNS Configuration

When deploying ingress, configure DNS:
- Get node IP: `kubectl get nodes -o wide`
- Create DNS record: `*.sdu.software` → `<node-ip>`
- Access services: `https://service.sdu.software:30443`

See `ingress/README.md` for detailed instructions.
