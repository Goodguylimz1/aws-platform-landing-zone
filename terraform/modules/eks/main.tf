# Thin wrapper around the widely used community EKS module, so environments
# get one opinionated, secure-by-default interface.
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = var.name
  cluster_version = var.kubernetes_version

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # API endpoint: private always on; public only when explicitly allowed, and restricted to known CIDRs.
  cluster_endpoint_private_access      = true
  cluster_endpoint_public_access       = var.public_endpoint
  cluster_endpoint_public_access_cidrs = var.api_allowed_cidrs

  # Control-plane audit trail
  cluster_enabled_log_types = ["api", "audit", "authenticator"]

  # IAM Roles for Service Accounts (pods get AWS permissions without node-wide access)
  enable_irsa = true

  # The identity that creates the cluster gets admin access via an EKS access entry.
  enable_cluster_creator_admin_permissions = true

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.instance_types

      min_size     = var.min_size
      max_size     = var.max_size
      desired_size = var.desired_size
    }
  }

  tags = var.tags
}
