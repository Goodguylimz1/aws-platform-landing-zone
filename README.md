# aws-platform-landing-zone

A small, readable reference for how I structure AWS infrastructure as code: reusable Terraform modules, separate production and non-production environments, CI quality gates, and a hardened Helm workload for Kubernetes.

It is a learning/portfolio project built from patterns I use day to day. It contains no employer or client code, and no secrets.

## What's inside

| Path | What it does |
|---|---|
| `terraform/modules/vpc` | VPC across 2 AZs, public/private subnets, NAT, locked-down default SG, VPC flow logs |
| `terraform/modules/ecr` | Container registry with immutable tags, scan-on-push, lifecycle policy |
| `terraform/modules/github_oidc` | Keyless GitHub Actions to AWS authentication, scoped to this repo, read-only by default |
| `terraform/environments/{nonprod,prod}` | Environment roots that compose the modules |
| `helm/sample-app` | Hardened chart: non-root, read-only filesystem, probes, resource limits, blue/green `color` label |
| `.github/workflows` | `terraform fmt/validate`, `tflint`, `trivy` IaC scan, `helm lint` |

See [docs/architecture.md](docs/architecture.md) for the diagram and design decisions.

## Quick start

```bash
cd terraform/environments/nonprod
cp terraform.tfvars.example terraform.tfvars   # set github_repo
terraform init
terraform plan
```

`terraform plan` needs AWS credentials. Applying creates billable resources (the NAT gateway is the main cost), so run `terraform destroy` when you are done.

Render the chart locally:

```bash
helm lint helm/sample-app
helm template sample helm/sample-app
```

## CI

Every pull request runs formatting, validation for both environments, `tflint`, and a Trivy configuration scan. The Trivy step currently reports findings without failing the build; flip `exit-code` to `"1"` in `terraform-ci.yml` to make it a hard gate.

## Roadmap

- [ ] EKS cluster module with managed node groups
- [ ] Argo CD for GitOps deployment of the Helm chart
- [ ] Remote state bootstrap module (S3 + DynamoDB locking)
- [ ] Grafana + Prometheus observability stack
- [ ] Policy as code (OPA/Conftest) checks in CI
