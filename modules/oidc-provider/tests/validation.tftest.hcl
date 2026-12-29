mock_provider "aws" {}

variables {
  issuer_url     = "https://issuer.example.org/clusters/test"
  client_id_list = ["sts.amazonaws.com"]
}

run "reject_http" {
  command = plan
  variables {
    issuer_url = "http://issuer.example.org"
  }
  expect_failures = [var.issuer_url]
}

run "reject_missing_host" {
  command = plan
  variables {
    issuer_url = "https:///clusters/test"
  }
  expect_failures = [var.issuer_url]
}

run "reject_bad_host" {
  command = plan
  variables {
    issuer_url = "https://issuer..example.org"
  }
  expect_failures = [var.issuer_url]
}

run "reject_credentials" {
  command = plan
  variables {
    issuer_url = "https://user@issuer.example.org"
  }
  expect_failures = [var.issuer_url]
}

run "reject_port" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org:443/test"
  }
  expect_failures = [var.issuer_url]
}

run "reject_query" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org/test?key=value"
  }
  expect_failures = [var.issuer_url]
}

run "reject_fragment" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org/test#fragment"
  }
  expect_failures = [var.issuer_url]
}

run "reject_invalid_path" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org/cluster name"
  }
  expect_failures = [var.issuer_url]
}

run "reject_long_issuer" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org/${format("%0255d", 0)}"
  }
  expect_failures = [var.issuer_url]
}

run "reject_no_clients" {
  command = plan
  variables {
    client_id_list = []
  }
  expect_failures = [var.client_id_list]
}

run "reject_blank_client" {
  command = plan
  variables {
    client_id_list = ["sts.amazonaws.com", "  "]
  }
  expect_failures = [var.client_id_list]
}

run "reject_null_client" {
  command = plan
  variables {
    client_id_list = [null]
  }
  expect_failures = [var.client_id_list]
}

run "reject_long_client" {
  command = plan
  variables {
    client_id_list = [format("%0256d", 0)]
  }
  expect_failures = [var.client_id_list]
}

run "reject_too_many_clients" {
  command = plan
  variables {
    client_id_list = [for i in range(101) : tostring(i)]
  }
  expect_failures = [var.client_id_list]
}

run "reject_empty_thumbprints" {
  command = plan
  variables {
    thumbprint_list = []
  }
  expect_failures = [var.thumbprint_list]
}

run "reject_non_hex_thumbprint" {
  command = plan
  variables {
    thumbprint_list = ["z${format("%039d", 0)}"]
  }
  expect_failures = [var.thumbprint_list]
}

run "reject_too_many_thumbprints" {
  command = plan
  variables {
    thumbprint_list = [for i in range(6) : sha1(tostring(i))]
  }
  expect_failures = [var.thumbprint_list]
}

run "reject_empty_client" {
  command = plan
  variables {
    client_id_list = [""]
  }
  expect_failures = [var.client_id_list]
}

run "reject_padded_client" {
  command = plan
  variables {
    client_id_list = ["sts.amazonaws.com "]
  }
  expect_failures = [var.client_id_list]
}

run "reject_invalid_escape" {
  command = plan
  variables {
    issuer_url = "https://issuer.example.org/clusters/%zz"
  }
  expect_failures = [var.issuer_url]
}

run "accept_upper_limits" {
  command = plan
  variables {
    issuer_url      = format("https://issuer.example.org/%0228d", 0)
    client_id_list  = [for i in range(100) : format("%0255d", i)]
    thumbprint_list = [for i in range(5) : sha1(tostring(i))]
  }

  assert {
    condition = (
      length(aws_iam_openid_connect_provider.this.url) == 255 &&
      length(aws_iam_openid_connect_provider.this.client_id_list) == 100 &&
      length(aws_iam_openid_connect_provider.this.thumbprint_list) == 5
    )
    error_message = "Accept the maximum issuer length, client ID count and length, and thumbprint count."
  }
}
