module "issuer" {
  source = "../.."

  issuer_url     = "https://issuer.example.org/clusters/demo"
  client_id_list = ["sts.amazonaws.com"]
  tags           = { Environment = "demo" }
}

output "provider_arn" {
  description = "ARN of the registered issuer."
  value       = module.issuer.provider_arn
}

output "audience_condition_key" {
  description = "IAM condition key for the issuer’s audience claim."
  value       = "${module.issuer.condition_key_prefix}:aud"
}
