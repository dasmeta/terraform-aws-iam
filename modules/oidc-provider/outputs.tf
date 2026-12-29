output "provider_arn" {
  description = "ARN of the IAM OIDC provider."
  value       = aws_iam_openid_connect_provider.this.arn
}

output "condition_key_prefix" {
  description = "Issuer without https://, including its full path, for IAM condition keys."
  value       = trimprefix(var.issuer_url, "https://")
}
