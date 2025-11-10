resource "kubectl_manifest" "ipaddresspool" {
  yaml_body = <<-YAML
    apiVersion: metallb.io/v1beta1
    kind: IPAddressPool
    metadata:
      name: ${var.ipaddresspool_name}
      namespace: ${var.metallb_namespace}
    spec:
      addresses:
        ${jsonencode(var.metallb_ip_ranges)}
  YAML
  depends_on = [time_sleep.wait_for_crds]
}