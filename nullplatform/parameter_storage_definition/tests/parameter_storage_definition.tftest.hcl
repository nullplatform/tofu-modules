mock_provider "nullplatform" {}
mock_provider "http" {}
mock_provider "external" {}

override_data {
  target = data.http.parameter_storage_spec_template
  values = {
    status_code   = 200
    response_body = "{}"
  }
}

override_data {
  target = data.external.parameter_storage_spec
  values = {
    result = {
      json = "{\"name\":\"Fixture\",\"icon\":\"fixture\",\"description\":\"Fixture\",\"category\":\"parameter-storage\",\"allow_dimensions\":true,\"schema\":{}}"
    }
  }
}

variables {
  nrn                                      = "organization=1:account=2"
  np_api_key                               = "unused"
  repository_parameter_storage_spec        = "https://raw.githubusercontent.com/org/repo"
  repository_parameter_storage_spec_branch = "v1.0.0"
  template_path                            = "specs/install/configuration.json.tpl"
}

run "public_repository_sends_no_auth_header" {
  command = plan

  assert {
    condition     = length(data.http.parameter_storage_spec_template.request_headers) == 0
    error_message = "without repository_token the spec should be downloaded without headers"
  }
}

run "private_repository_sends_bearer_token" {
  command = plan

  variables {
    repository_token = "secret-token"
  }

  assert {
    condition     = data.http.parameter_storage_spec_template.request_headers["Authorization"] == "Bearer secret-token"
    error_message = "repository_token should be sent as a Bearer Authorization header"
  }

  assert {
    condition     = data.http.parameter_storage_spec_template.url == "https://raw.githubusercontent.com/org/repo/v1.0.0/specs/install/configuration.json.tpl"
    error_message = "the token should not change the download URL"
  }
}

run "empty_repository_token_is_rejected" {
  command = plan

  variables {
    repository_token = "   "
  }

  expect_failures = [var.repository_token]
}
