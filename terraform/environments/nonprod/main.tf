terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.81"
    }
  }

  # Remote state: create the bucket + lock table once, then uncomment.
  # backend "s3" {
  #   bucket         = "<your-terraform-state-bucket>"
  #   key            = "landing-zone/nonprod/terraform.tfstate"
  #   region         = "eu-central-1"
  #   dynamodb_table = "<your-lock-table>"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "aws-platform-landing-zone"
      Environment = "nonprod"
      ManagedBy   = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "platform-nonprod"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "vpc" {
  source = "../../modules/vpc"

  name       = local.name
  cidr_block = "10.10.0.0/16"
  azs        = local.azs
}

module "ecr" {
  source = "../../modules/ecr"

  name         = "${local.name}/sample-app"
  force_delete = true
}

module "github_oidc" {
  source = "../../modules/github_oidc"

  role_name       = "${local.name}-github-ci"
  github_repo     = var.github_repo
  create_provider = var.create_oidc_provider
}

module "eks" {
  source = "../../modules/eks"

  name               = local.name
  kubernetes_version = var.kubernetes_version
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids

  public_endpoint   = true
  api_allowed_cidrs = var.api_allowed_cidrs

  min_size     = 1
  max_size     = 3
  desired_size = 2
}
