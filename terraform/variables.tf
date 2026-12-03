variable "app_name" {
  type        = string
  default     = "DormHelper"
  description = "Application name"
}

variable "environment" {
  type        = string
  default     = "lab4-local"
  description = "Target environment name"
}

variable "target_dir" {
  type        = string
  default     = "/tmp/dormhelper-infra"
  description = "Local directory provisioned by Terraform"
}
