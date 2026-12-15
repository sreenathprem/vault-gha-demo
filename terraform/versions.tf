terraform {
  # Write-only attributes and ephemeral resources need 1.11+.
  required_version = ">= 1.11"

  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.14"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}

# Uses vault_token from terraform.tfvars when set; otherwise VAULT_TOKEN from
# the environment (an HCP Vault admin token).
provider "vault" {
  address   = var.vault_address
  namespace = var.vault_namespace
  token     = var.vault_token
}
