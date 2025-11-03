apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: ${name}
  namespace: ${namespace}
spec:
  secretName: ${secret_name}
  issuerRef:
    name: ${issuer_name}
    kind: ClusterIssuer
  dnsNames:
%{ for dns_name in dns_names ~}
  - ${dns_name}
%{ endfor ~}
