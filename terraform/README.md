# Terraform Directory Structure

This Terraform workspace manages Kubernetes infrastructure and applications using Terraform and Helm.

## Root Directory (`terraform/`)

Core infrastructure configuration:

- **main.tf** - Entry point and resource organization
- **providers.tf** - Terraform and Kubernetes provider configuration
- **variables.tf** - Input variables
- **namespaces.tf** - Kubernetes namespaces
- **monitoring.tf** - Prometheus, Grafana, Loki, and Promtail stack
- **kubeconfig.yaml** - Kubernetes cluster configuration

## Subdirectories

### `ingress/`
NGINX Ingress Controller and TLS certificate management:
- **main.tf** - Ingress resources
- **providers.tf** - Provider configuration
- **variables.tf** - Ingress-specific variables
- **outputs.tf** - Output values
- **templates/** - Certificate and ClusterIssuer templates
- **README.md** - Module documentation

### `longhorn/`
Longhorn distributed storage system:
- **longhorn.tf** - Longhorn helm release, UI service, and ingress
- **providers.tf** - Provider configuration
- **variables.tf** - Longhorn-specific variables
- **outputs.tf** - Output values

### `minecraft/`
Minecraft server deployment:
- **minecraft.tf** - Server configuration
- **providers.tf** - Provider configuration
- **variables.tf** - Minecraft-specific variables
- **outputs.tf** - Output values

### `manifests/`
Additional Kubernetes manifests:
- **excalidraw.yaml** - Excalidraw deployment
- **hello-test.yaml** - Test deployment
- **swingmx.yaml** - SwingMX deployment

### `values/`
Helm chart values configurations:
- **grafana-values.yaml** - Grafana Helm values
- **loki-values.yaml** - Loki Helm values
- **longhorn-values.yaml** - Longhorn Helm values
- **prometheus-values.yaml** - Prometheus Helm values
- **promtail-values.yaml** - Promtail Helm values

## Deployment

### Main Infrastructure
```bash
cd terraform
terraform init
terraform apply
```

### Ingress Module (separate state)
```bash
cd terraform/ingress
terraform init
terraform apply
```

### Longhorn Module (separate state)
```bash
cd terraform/longhorn
terraform init
terraform apply
```

For detailed ingress setup, see `ingress/README.md`.
