# GitOps with Argo CD

Git is the source of truth: merging a change to `main` is what deploys it. Argo CD continuously compares the cluster with this repo and reconciles any drift.

```
gitops/
  bootstrap/root-app.yaml   # applied once; watches gitops/apps/
  apps/sample-app.yaml      # deploys helm/sample-app into the sample-app namespace
```

## Setup (requires a running cluster, which costs money: destroy it afterwards)

```bash
# 1. Deploy the cluster (nonprod example)
cd terraform/environments/nonprod && terraform apply

# 2. Point kubectl at it
aws eks update-kubeconfig --name platform-nonprod --region eu-central-1

# 3. Install Argo CD
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd --namespace argocd --create-namespace

# 4. Hand control to Git
kubectl apply -f gitops/bootstrap/root-app.yaml

# 5. Watch it sync
kubectl -n argocd get applications
```

To add another service, drop a new `Application` manifest into `gitops/apps/` and merge it. No cluster access needed.

## Notes

- `prune` and `selfHeal` are on: anything deleted from Git is removed from the cluster, and manual `kubectl` edits are reverted.
- The Argo CD install itself is a one-time bootstrap step. In a larger setup it would also be managed through GitOps.
- Update `repoURL` if you fork this repo.
