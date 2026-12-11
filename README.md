# aws-platform-landing-zone

A small, readable reference for how I structure AWS infrastructure as code: reusable Terraform modules, separate production and non-production environments, CI quality gates, and a hardened Helm workload for Kubernetes.

It is a learning/portfolio project built from patterns I use day to day. It contains no employer or client code, and no secrets.

## What's inside

| Path | What it does |
|---|---|
| `terraform/modules/vpc` | VPC across 2 AZs, public/private subnets, NAT, locked-down default SG, VPC flow logs |
| `terraform/modules/ecr` | Container registry with immutable tags, scan-on-push, lifecycle policy |
| `terraform/modules/github_oidc` | Keyless GitHub Actions to AWS authentication, scoped to this repo, read-only by default |
| `terraform/modules/eks` | EKS cluster (wraps the community module): private nodes, audit logging, IRSA, public API restricted by CIDR or off |
| `terraform/bootstrap` | One-time setup of the remote state backend: encrypted, versioned S3 bucket plus DynamoDB lock table |
| `terraform/environments/{nonprod,prod}` | Environment roots that compose the modules |
| `helm/sample-app` | Hardened chart: non-root, read-only filesystem, probes, resource limits, blue/green `color` label |
| `.github/workflows` | `terraform fmt/validate`, `tflint`, `trivy` IaC scan, `helm lint`, `terraform plan` comment on pull requests |
| `gitops/` | Argo CD app-of-apps setup that deploys the Helm chart from Git |
| `docs/` | Architecture, SLOs and error budget policy, incident runbook, postmortem template |

See [docs/architecture.md](docs/architecture.md) for the diagram and design decisions, and [gitops/README.md](gitops/README.md) for deploying with Argo CD.

## Quick start

```bash
cd terraform/environments/nonprod
cp terraform.tfvars.example terraform.tfvars   # set github_repo
terraform init
terraform plan
```

`terraform plan` needs AWS credentials. Applying creates billable resources (the EKS control plane, worker nodes and NAT gateway are the main costs), so run `terraform destroy` when you are done. Set `kubernetes_version` and `api_allowed_cidrs` in `terraform.tfvars` (see the example file).

Render the chart locally:

```bash
helm lint helm/sample-app
helm template sample helm/sample-app
```

## Remote state (optional first step)

```bash
cd terraform/bootstrap
cp terraform.tfvars.example terraform.tfvars   # set a globally unique bucket_name
terraform init && terraform apply
```

Then uncomment the `backend "s3"` block in each environment and fill in the bucket and table names.

## CI

Every pull request runs formatting, validation for both environments, `tflint`, and a Trivy configuration scan. The Trivy step currently reports findings without failing the build; flip `exit-code` to `"1"` in `terraform-ci.yml` to make it a hard gate.

The `terraform-plan` workflow posts a plan as a PR comment. It stays dormant until you set the repository variable `AWS_PLAN_ROLE_ARN` to the `ci_role_arn` output of an environment (read-only role, no stored keys). Dependabot keeps GitHub Actions and Terraform providers up to date.

## Roadmap

- [x] EKS cluster module with managed node groups
- [x] Argo CD for GitOps deployment of the Helm chart
- [x] Remote state bootstrap (S3 + DynamoDB locking)
- [x] `terraform plan` on pull requests
- [x] SLOs, runbook and postmortem template
- [ ] Grafana + Prometheus observability stack
- [ ] Policy as code (OPA/Conftest) checks in CI
