# Everything for this demo lives in its own namespace under the provider's
# namespace: admin/cicd on HCP Vault Dedicated.

resource "vault_namespace" "cicd" {
  path = var.vault_child_namespace
}

locals {
  # Relative to the provider namespace; used by every Vault resource here.
  vault_ns = vault_namespace.cicd.path_fq

  # What clients (the workflow, the vault CLI) send as X-Vault-Namespace.
  vault_ns_full = "${var.vault_namespace}/${vault_namespace.cicd.path_fq}"
}
