variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state, e.g. lirim-tfstate-<random>."
  type        = string
}

variable "lock_table_name" {
  description = "DynamoDB table used for state locking."
  type        = string
  default     = "terraform-locks"
}
