variable "github_org" {
  description = "GitHub organization or username that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "Repository name (without the org prefix) allowed to assume the CI roles."
  type        = string
}

variable "state_bucket_arn" {
  description = "ARN of the S3 bucket holding Terraform state."
  type        = string
}

variable "plan_role_name" {
  description = "Name for the read-only role assumed by pull request workflows."
  type        = string
  default     = "gha-plan"
}

variable "apply_role_name" {
  description = "Name for the deploy role assumed by workflows on the default branch."
  type        = string
  default     = "gha-apply"
}

variable "apply_branch" {
  description = "Branch allowed to assume the apply role."
  type        = string
  default     = "main"
}

variable "apply_policy_json" {
  description = "IAM policy document (JSON) granting the apply role its deploy permissions. Scope this to what your workloads actually manage."
  type        = string
}
