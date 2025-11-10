# l2advertisement.tf
resource "kubectl_manifest" "l2advertisement" {
  yaml_body = <<-YAML
    apiVersion: metallb.io/v1beta1
    kind: L2Advertisement
    metadata:
      name: ${var.l2_advertisement_name}
      namespace: ${var.metallb_namespace}
    spec:
      ipAddressPools:
        - ${var.ipaddresspool_name}
  YAML
  depends_on = [kubectl_manifest.ipaddresspool]
}