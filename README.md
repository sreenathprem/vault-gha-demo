# GitHub Actions + HCP Vault: static secret with GitHub OIDC login

A GitHub Actions pipeline reads a service account's API key from HCP Vault. It logs in with the identity token GitHub gives every run, so the repository stores no credentials, and only one repository and branch can read the key. When the key is rotated in Vault, the next run gets the new value without any change to the repository.

```mermaid
sequenceDiagram
    participant GA as GitHub Actions run
    participant GH as GitHub (OIDC)
    participant V as HCP Vault (admin/cicd)

    Note over GA: Step 2 is hashicorp/vault-action
    GA->>GH: Request identity token (aud=hcp-vault)
    GH-->>GA: Signed JWT: repository, ref, actor, run_id
    GA->>V: Log in with JWT (role gha-demo-app)
    V->>V: Check signature, audience, repository, ref
    V-->>GA: Vault token (5 min, policy gha-demo-app)
    GA->>V: Read kv/ci/demo-app
    V-->>GA: username / api_key (as masked env vars)
    Note over GA: 3. Use the secret
```

## The policies

Two pieces control who can read the secret. Both are in Terraform.

| Layer | Answers | File |
|---|---|---|
| JWT auth role `gha-demo-app` | **Who** may log in: tokens signed by GitHub (`token.actions.githubusercontent.com`), with audience `hcp-vault`, from one repository and the `main` branch only | [terraform/vault_github_auth.tf](terraform/vault_github_auth.tf) |
| Vault ACL policy `gha-demo-app` | **What** they may read: `kv/ci/demo-app`, nothing else | [policies/gha-demo-app.hcl](policies/gha-demo-app.hcl) |

The secret itself is a KV v2 entry, `kv/ci/demo-app`, with `username` and `api_key` ([terraform/vault_kv.tf](terraform/vault_kv.tf)). Terraform generates the API key during `apply` and writes it to Vault without saving it in Terraform state.

The pipeline is [.github/workflows/vault-static-secret.yml](.github/workflows/vault-static-secret.yml). It logs in and reads the secret with [hashicorp/vault-action](https://github.com/hashicorp/vault-action) (`method: jwt`), which uses the run's GitHub OIDC token.

## Setup

You need an HCP Vault Dedicated cluster with a public endpoint and a repository on github.com.

1. **Configure Terraform.**
   ```sh
   cd terraform
   cp terraform.tfvars.example terraform.tfvars   # fill in vault_address, github_repository
   export VAULT_TOKEN=<HCP Vault admin token>     # HCP portal → cluster → Generate token,
                                                  # or vault_token in terraform.tfvars
   ```

2. **Apply.** Terraform creates the namespace `admin/cicd` and everything in it.
   ```sh
   terraform init && terraform apply
   ```

3. **Set the repository secret and variable.** `VAULT_ADDR` is a repository secret. It isn't a credential, but as a secret GitHub masks the cluster address in the run logs, which matters if the repository is public. `VAULT_NAMESPACE` = `admin/cicd` is a plain variable. Terraform prints the commands:
   ```sh
   gh auth login
   terraform output -raw github_settings_commands | sh
   ```
   Or add them under **Settings → Secrets and variables → Actions** (`VAULT_ADDR` on the **Secrets** tab, `VAULT_NAMESPACE` on the **Variables** tab). If your runners use a label other than `ubuntu-latest`, also set the variable `RUNNER_LABEL`.

4. **Push this folder** to the repository's `main` branch. The workflow runs on push, or start it from the Actions tab.

## Running the demo

Open the workflow run and go through the three steps:

1. **Identity.** Point at `repository` and `ref` in the printed claims. That is what Vault checks. (This step only prints them; vault-action requests its own token.)
2. **Vault login and read.** vault-action logs in with the GitHub JWT as role `gha-demo-app` and reads `kv/ci/demo-app`. Show the token's policy and metadata (repository, workflow, run ID, actor) in the Vault UI or audit log.
3. **Use it.** The username and API key print as `***`: GitHub masks them in the logs. Note the API key fingerprint.

**Rotation:** change `api_key` in the Vault UI (namespace `admin/cicd` → `kv` → `ci/demo-app` → Create new version), or increase `demo_secret_version` and run `terraform apply`. Rerun the workflow: the fingerprint is different, and nothing in the repository changed.

**Denial:** run the workflow from another branch (`workflow_dispatch` → pick a branch). vault-action fails at step 2 because Vault refuses the login: `ref` doesn't match.

## Cleanup

```sh
cd terraform && terraform destroy
```

## Notes for production

- **Rotation:** for credentials that Vault can manage itself (databases, cloud accounts), dynamic secrets avoid long-lived values altogether. Static secrets suit API keys issued by third parties.
- **Narrower access:** bind the role to a GitHub environment (`environment` claim) to require approvals before a run can read the secret.
