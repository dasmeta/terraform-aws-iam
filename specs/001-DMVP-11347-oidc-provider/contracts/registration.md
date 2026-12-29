# Terraform contract

Require `issuer_url` and `client_id_list`. Accept `tags` (default empty map)
and `thumbprint_list` (default null). Return `provider_arn` from the resource
and `condition_key_prefix` by removing one leading `https://` from the input.
The latter is available during planning when the issuer is known.
