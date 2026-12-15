# Vault ACL policy: gha-demo-app
#
# Attached to the Vault token a GitHub Actions run receives after it proves
# its identity (see the JWT role in terraform/vault_github_auth.tf).
#
# It grants exactly one thing: read the demo app's static secret.
# KV v2 keeps the data under kv/data/<name>.

path "kv/data/ci/demo-app" {
  capabilities = ["read"]
}
