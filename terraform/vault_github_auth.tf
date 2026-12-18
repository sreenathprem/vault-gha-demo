# Who may read the secret: GitHub Actions runs prove their identity with a
# GitHub-signed OIDC token. No credentials are stored in GitHub.

locals {
  # The OIDC issuer for GitHub Actions on github.com.
  github_oidc_issuer = "https://token.actions.githubusercontent.com"
}

resource "vault_jwt_auth_backend" "github" {
  namespace   = local.vault_ns
  path        = "jwt-github"
  description = "GitHub Actions OIDC (github.com)"

  # Vault downloads GitHub's signing keys from the issuer itself.
  bound_issuer       = local.github_oidc_issuer
  oidc_discovery_url = local.github_oidc_issuer
}

resource "vault_jwt_auth_backend_role" "gha_demo_app" {
  namespace = local.vault_ns
  backend   = vault_jwt_auth_backend.github.path
  role_name = "gha-demo-app"
  role_type = "jwt"

  # The token must be meant for Vault...
  bound_audiences = [var.github_oidc_audience]

  # ...and come from this repository and branch only.
  bound_claims_type = "string"
  bound_claims = {
    repository = var.github_repository
    ref        = var.github_ref
  }

  user_claim = "actor"

  # Copied into the Vault token's metadata, so the audit log shows which run asked.
  claim_mappings = {
    repository = "repository"
    workflow   = "workflow"
    run_id     = "run_id"
    actor      = "actor"
    ref        = "ref"
  }

  token_policies = [vault_policy.gha_demo_app.name]
  token_ttl      = 300 # long enough for the job; the token can't be renewed past 10 min
  token_max_ttl  = 600
}

# What a run may do once it is logged in (policies/gha-demo-app.hcl).
resource "vault_policy" "gha_demo_app" {
  namespace = local.vault_ns
  name      = "gha-demo-app"
  policy    = file("${path.module}/../policies/gha-demo-app.hcl")
}
