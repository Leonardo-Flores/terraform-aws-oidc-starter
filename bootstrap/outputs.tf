output "state_bucket" {
  description = "Set this as the TF_STATE_BUCKET repository variable."
  value       = aws_s3_bucket.tfstate.bucket
}

output "plan_role_arn" {
  description = "Set this as the PLAN_ROLE_ARN repository variable."
  value       = module.github_oidc.plan_role_arn
}

output "apply_role_arn" {
  description = "Set this as the APPLY_ROLE_ARN repository variable."
  value       = module.github_oidc.apply_role_arn
}
