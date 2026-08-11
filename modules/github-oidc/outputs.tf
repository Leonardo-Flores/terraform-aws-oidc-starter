output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider."
  value       = aws_iam_openid_connect_provider.github.arn
}

output "plan_role_arn" {
  description = "Role assumed by pull request workflows (read-only)."
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "Role assumed by default-branch workflows (deploy)."
  value       = aws_iam_role.apply.arn
}
