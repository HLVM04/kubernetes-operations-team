# Terraform Directory Structure

This Terraform workspace manages Kubernetes infrastructure and applications using Terraform and Helm.

## Root Directory (`terraform/`)

Core infrastructure configuration for the root module:

- **main.tf** - Entry point and resource organization documentation
- **providers.tf** - Terraform and Kubernetes provider configuration
- **variables.tf** - Input variables (e.g., kubeconfig_path)
- **namespaces.tf** - Kubernetes namespaces
- **kubeconfig.yaml** - Kubernetes cluster configuration file

## Subdirectories

### `ingress/` - Separate Terraform State
NGINX Ingress Controller and TLS certificate management:
- **main.tf** - Ingress resources (NGINX controller, cert-manager setup)
- **providers.tf** - Provider configuration
- **variables.tf** - Ingress-specific variables
- **outputs.tf** - Output values
- **templates/** - Certificate and ClusterIssuer Helm value templates
- **README.md** - Module documentation

### `longhorn/` - Separate Terraform State
Longhorn distributed storage system:
- **longhorn.tf** - Longhorn Helm release, UI service, and ingress
- **providers.tf** - Provider configuration
- **variables.tf** - Longhorn-specific variables
- **outputs.tf** - Output values
- **values/** - Longhorn Helm values configuration

### `monitoring/` - Separate Terraform State
Prometheus, Grafana, Loki, and Promtail monitoring stack:
- **monitoring.tf** - Prometheus, Grafana, Loki, Promtail Helm releases and ingresses
- **providers.tf** - Provider configuration
- **variables.tf** - Monitoring-specific variables
- **outputs.tf** - Output values
- **values/** - Helm values configurations for all monitoring components
  - **prometheus-values.yaml** - Prometheus Helm values
  - **grafana-values.yaml** - Grafana Helm values
  - **loki-values.yaml** - Loki Helm values
  - **promtail-values.yaml** - Promtail Helm values

### `minecraft/` - Separate Terraform State
Minecraft server deployment:
- **minecraft.tf** - Server configuration, PVC, and service
- **providers.tf** - Provider configuration
- **variables.tf** - Minecraft-specific variables
- **outputs.tf** - Output values

### `manifests/`
Additional Kubernetes manifests (not managed by Terraform):
- **excalidraw.yaml** - Excalidraw deployment
- **hello-test.yaml** - Test deployment
- **swingmx.yaml** - SwingMX deployment

### `backup/`
Terraform state backups:
- **terraform.tfstate** - Main state file backup
- **terraform.tfstate.*.backup** - Timestamped state backups

## Deployment

### Root Module (Main Infrastructure)
```bash
cd terraform
terraform init
terraform apply
```

### Ingress Module (NGINX + Cert-Manager)
Each submodule maintains its own separate Terraform state.
```bash
cd terraform/ingress
terraform init
terraform apply
```

### Longhorn Module (Distributed Storage)
```bash
cd terraform/longhorn
terraform init
terraform apply
```

### Monitoring Module (Prometheus, Grafana, Loki, Promtail)
```bash
cd terraform/monitoring
terraform plan  
terraform apply
```

### Minecraft Module (Game Server)
```bash
cd terraform/minecraft
terraform init
terraform apply
```

For detailed module-specific documentation, see the README.md in each subdirectory.
