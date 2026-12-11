variable "name" {
  description = "Repository name."
  type        = string
}

variable "keep_last" {
  description = "How many images to retain."
  type        = number
  default     = 20
}

variable "force_delete" {
  description = "Allow deleting a repository that still contains images (enable only for non-prod)."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
