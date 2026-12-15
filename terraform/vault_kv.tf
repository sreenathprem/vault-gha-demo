# The static secret the pipeline reads: a KV v2 store with one secret,
# kv/ci/demo-app, holding a service account's username and API key.

resource "vault_mount" "kv" {
  namespace   = local.vault_ns
  path        = "kv"
  type        = "kv"
  options     = { version = "2" }
  description = "Static secrets for CI/CD"
}

# Generated during apply only; never saved in Terraform state.
ephemeral "random_password" "demo_api_key" {
  length  = 32
  special = false
}

resource "vault_kv_secret_v2" "demo_app" {
  namespace = local.vault_ns
  mount     = vault_mount.kv.path
  name      = "ci/demo-app"

  # Write-only: Terraform sends the value to Vault but does not store it.
  # Increase demo_secret_version to write a new API key (rotation).
  data_json_wo = jsonencode({
    username = var.demo_username
    api_key  = ephemeral.random_password.demo_api_key.result
  })
  data_json_wo_version = var.demo_secret_version

  # Don't read the secret back, so it never lands in state.
  disable_read = true
}
