# Architecture

```mermaid
flowchart LR
  dev[Engineer] -->|pull request| gh[GitHub]
  gh -->|OIDC, no stored keys| ci[GitHub Actions]
  ci -->|fmt, validate, tflint, trivy| checks[Quality gates]
  ci -->|assumes read-only role| aws[(AWS account)]
  subgraph aws_env[Per environment: nonprod / prod]
    vpc[VPC: 2 AZs, public + private subnets, NAT]
    flow[VPC flow logs to CloudWatch]
    ecr[ECR: immutable tags, scan on push]
    eks[EKS: private nodes, audit logs, IRSA]
    vpc --- flow
    vpc --- eks
  end
  aws --> aws_env
  gh -->|Git is the source of truth| argo[Argo CD in cluster]
  argo -->|syncs Helm chart| eks
```

## Design decisions

- **Separate environments, shared modules.** `nonprod` and `prod` call the same modules, so they differ only in inputs (CIDR, ECR force-delete).
- **No long-lived credentials.** CI assumes an IAM role through GitHub OIDC. The trust policy is scoped to one repository and specific refs.
- **Least privilege by default.** The CI role is read-only (enough for `terraform plan`). Write access should be added deliberately and separately.
- **Security by design.** Default security group is locked down, flow logs are on, ECR is immutable and scanned on push.
- **Cost-aware defaults.** One NAT gateway per environment. For production resilience, use one per AZ.
- **Blue-green workload pattern.** The Helm chart takes a `color` value so two releases can run side by side. Traffic is switched by repointing the Service/Ingress selector.
- **EKS by design.** Nodes run in private subnets, the control plane logs api/audit/authenticator events, and IRSA gives pods scoped AWS permissions. The public API endpoint is off in prod and restricted to listed CIDRs elsewhere.
- **GitOps deployment.** Argo CD reconciles the cluster from `main` (app-of-apps pattern), so merging a pull request is the deployment, and manual drift is reverted.
