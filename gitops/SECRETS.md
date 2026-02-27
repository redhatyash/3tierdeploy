# GitHub Actions — Required Secrets & Variables

Configure these in your GitHub repository:
Settings → Secrets and variables → Actions

## Required Secrets

| Secret Name         | Description                                              | How to get                                           |
|---------------------|----------------------------------------------------------|------------------------------------------------------|
| `AWS_ACCOUNT_ID`    | Your 12-digit AWS account ID                            | `aws sts get-caller-identity --query Account`        |
| `SONAR_TOKEN`       | SonarQube authentication token                          | SonarQube → My Account → Security → Generate Token  |
| `SONAR_HOST_URL`    | SonarQube server URL                                    | e.g. `https://sonarqube.yourcompany.com`            |

## Required Variables (non-sensitive)

| Variable            | Description                   | Example                  |
|---------------------|-------------------------------|--------------------------|
| `AWS_REGION`        | AWS region for deployment     | `us-east-1`              |

## GitHub Environment Setup

Create a `production` environment in GitHub:
Settings → Environments → New environment → "production"

Configure:
- Required reviewers: your team leads
- Deployment branches: `main` only
- Environment secrets (override repo secrets if needed)

## AWS IAM: GitHub OIDC Trust

The Terraform `prod/main.tf` creates the GitHub Actions IAM role automatically.
The OIDC trust policy scopes access to your specific repo:

```
token.actions.githubusercontent.com:sub
= repo:<github_org>/<github_repo>:*
```

Set `github_org` and `github_repo` in `prod.tfvars` before applying.

## SonarQube Setup

### SonarCloud (hosted — easiest)
1. Go to https://sonarcloud.io
2. Import your GitHub repo
3. Get project key and token
4. Set `SONAR_HOST_URL=https://sonarcloud.io`

### Self-hosted SonarQube
1. Deploy SonarQube (or use the docker-compose profile: `--profile security`)
2. Create a project, generate a token
3. Point `SONAR_HOST_URL` to your instance

## Trivy Configuration

Trivy runs automatically in the pipeline. To customize severity thresholds,
edit `.github/workflows/ci-cd.yml`:

```yaml
severity: "CRITICAL,HIGH"   # Change to add MEDIUM if needed
exit-code: "1"              # Set to "0" to make non-blocking
ignore-unfixed: true        # Skip CVEs with no fix available
```

Add a `.trivyignore` file to suppress specific CVE IDs:
```
# .trivyignore
CVE-2023-XXXXX   # Justification: not exploitable in our context
```
