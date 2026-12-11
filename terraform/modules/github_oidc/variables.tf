variable "role_name" {
  type = string
}

variable "github_repo" {
  description = "owner/repo that is allowed to assume the role."
  type        = string
}

variable "allowed_refs" {
  description = "Git refs allowed to assume the role, e.g. [\"ref:refs/heads/main\", \"pull_request\"]."
  type        = list(string)
  default     = ["ref:refs/heads/main", "pull_request"]
}

variable "create_provider" {
  description = "Create the OIDC provider (only one can exist per AWS account)."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
