variable "name" {
  description = "Cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, e.g. \"1.34\". Use a version that is currently in standard support (check the AWS EKS docs) to avoid extended-support charges."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the control plane ENIs and worker nodes."
  type        = list(string)
}

variable "public_endpoint" {
  description = "Expose the Kubernetes API publicly (restricted to api_allowed_cidrs)."
  type        = bool
  default     = false
}

variable "api_allowed_cidrs" {
  description = "CIDR blocks allowed to reach the public API endpoint. Only used when public_endpoint is true."
  type        = list(string)
  default     = []
}

variable "instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "min_size" {
  type    = number
  default = 1
}

variable "max_size" {
  type    = number
  default = 3
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
