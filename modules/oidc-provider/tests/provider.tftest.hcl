mock_provider "aws" {
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/issuer.example.org/clusters/Blue/"
    }
  }
}

variables {
  issuer_url     = "https://issuer.example.org/clusters/Blue/"
  client_id_list = ["sts.amazonaws.com", "example-client"]
  tags           = { Environment = "test" }
}

run "initial" {
  command = plan

  assert {
    condition     = var.thumbprint_list == null
    error_message = "Default to IAM certificate handling."
  }
}

run "registration" {
  command = apply

  assert {
    condition = (
      aws_iam_openid_connect_provider.this.url == var.issuer_url &&
      aws_iam_openid_connect_provider.this.client_id_list == var.client_id_list &&
      aws_iam_openid_connect_provider.this.tags == var.tags
    )
    error_message = "Register only the supplied audiences and preserve the full issuer and tags."
  }

  assert {
    condition = (
      output.provider_arn == "arn:aws:iam::123456789012:oidc-provider/issuer.example.org/clusters/Blue/" &&
      output.condition_key_prefix == "issuer.example.org/clusters/Blue/"
    )
    error_message = "Return the provider ARN and remove only the leading scheme from the issuer."
  }
}

run "repeat" {
  command = plan

  variables {
    client_id_list = ["example-client", "sts.amazonaws.com"]
  }

  assert {
    condition     = output.provider_arn == run.registration.provider_arn
    error_message = "Reordering audiences must keep the existing provider."
  }
}

run "explicit_thumbprints" {
  command = plan

  variables {
    issuer_url      = "https://issuer.example.org"
    client_id_list  = ["example-client"]
    thumbprint_list = [sha1("test-current"), sha1("test-next")]
  }

  assert {
    condition = (
      aws_iam_openid_connect_provider.this.thumbprint_list == var.thumbprint_list &&
      aws_iam_openid_connect_provider.this.client_id_list == toset(["example-client"]) &&
      output.condition_key_prefix == "issuer.example.org"
    )
    error_message = "Support certificate rotation and do not inject a default audience."
  }
}
