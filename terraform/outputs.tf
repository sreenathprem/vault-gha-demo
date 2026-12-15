output "vault_namespace" {
  description = "Full Vault namespace the demo lives in. Set this as VAULT_NAMESPACE."
  value       = local.vault_ns_full
}

output "secret_path" {
  description = "Where the pipeline's static secret lives (KV v2)."
  value       = "${vault_mount.kv.path}/${vault_kv_secret_v2.demo_app.name}"
}

output "github_variables_commands" {
  description = "Run these to set the repository variables the workflow reads. None of them is a secret."
  value       = <<-EOT
    gh variable set VAULT_ADDR      -R ${var.github_repository} -b '${var.vault_address}'
    gh variable set VAULT_NAMESPACE -R ${var.github_repository} -b '${local.vault_ns_full}'
  EOT
}
