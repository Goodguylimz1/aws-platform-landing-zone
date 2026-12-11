variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "github_repo" {
  description = "owner/repo allowed to assume the CI role, e.g. Goodguylimz1/aws-platform-landing-zone"
  type        = string
}

variable "create_oidc_provider" {
  description = "Set to false in the second environment deployed to the same AWS account."
  type        = bool
  default     = true
}
