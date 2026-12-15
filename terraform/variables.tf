variable "vault_address" {
  description = "Public address of the HCP Vault Dedicated cluster, e.g. https://my-cluster.vault.xxxx.aws.hashicorp.cloud:8200."
  type        = string
}

# Optional. Leave unset to use the VAULT_TOKEN environment variable.
# Set in terraform.tfvars (ignored by git). Not saved in Terraform state.
variable "vault_token" {
  description = "HCP Vault admin token for Terraform. Optional; defaults to VAULT_TOKEN."
  type        = string
  default     = null
  sensitive   = true
}

variable "vault_namespace" {
  description = "Vault namespace. HCP Vault Dedicated uses 'admin'."
  type        = string
  default     = "admin"
}

variable "vault_child_namespace" {
  description = "Namespace Terraform creates under vault_namespace for this demo (admin/cicd)."
  type        = string
  default     = "cicd"
}

variable "github_repository" {
  description = "The only repository allowed to get credentials, as owner/repo."
  type        = string
}

variable "github_ref" {
  description = "The only git ref allowed to get credentials."
  type        = string
  default     = "refs/heads/main"
}

variable "github_oidc_audience" {
  description = "Audience the workflow requests in its OIDC token. Must match the workflow's OIDC_AUDIENCE."
  type        = string
  default     = "hcp-vault"
}

variable "demo_username" {
  description = "Service account username stored next to the API key in kv/ci/demo-app."
  type        = string
  default     = "svc-demo-app"
}

variable "demo_secret_version" {
  description = "Increase by one and apply to write a new random API key (rotation)."
  type        = number
  default     = 1
}
