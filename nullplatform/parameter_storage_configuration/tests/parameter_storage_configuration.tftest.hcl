mock_provider "nullplatform" {}

variables {
  nrn = "organization=1:account=2"
}

run "secrets_manager_defaults" {
  command = plan

  variables {
    type = "aws-secrets-manager"
  }

  assert {
    condition     = nullplatform_provider_config.parameter_store_configuration.type == "aws-secrets-manager"
    error_message = "type should be aws-secrets-manager"
  }

  assert {
    condition     = jsonencode(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).sensibility.applies_to) == jsonencode(["secret"])
    error_message = "aws-secrets-manager should default applies_to to [secret]"
  }

  assert {
    condition     = !can(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.tier)
    error_message = "tier must not be sent for aws-secrets-manager"
  }
}

run "parameter_store_defaults" {
  command = plan

  variables {
    type = "aws-parameter-store"
  }

  assert {
    condition     = nullplatform_provider_config.parameter_store_configuration.type == "aws-parameter-store"
    error_message = "type should be aws-parameter-store"
  }

  assert {
    condition     = jsonencode(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).sensibility.applies_to) == jsonencode(["non_secret"])
    error_message = "aws-parameter-store should default applies_to to [non_secret]"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.tier == "Standard"
    error_message = "tier should default to Standard"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.kms_key_id == ""
    error_message = "kms_key_id should default to empty"
  }
}

run "parameter_store_overrides" {
  command = plan

  variables {
    type       = "aws-parameter-store"
    tier       = "Advanced"
    kms_key_id = "alias/my-key"
    applies_to = ["secret", "non_secret"]
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.tier == "Advanced"
    error_message = "tier override should be applied"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.kms_key_id == "alias/my-key"
    error_message = "kms_key_id override should be applied"
  }

  assert {
    condition     = length(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).sensibility.applies_to) == 2
    error_message = "applies_to override should be applied"
  }
}

run "tier_rejected_for_secrets_manager" {
  command = plan

  variables {
    type = "aws-secrets-manager"
    tier = "Standard"
  }

  expect_failures = [var.tier]
}

run "gcp_secret_manager_defaults" {
  command = plan

  variables {
    type       = "gcp-secret-manager"
    project_id = "example-project"
  }

  assert {
    condition     = nullplatform_provider_config.parameter_store_configuration.type == "gcp-secret-manager"
    error_message = "type should be gcp-secret-manager"
  }

  assert {
    condition     = jsonencode(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).sensibility.applies_to) == jsonencode(["secret"])
    error_message = "gcp-secret-manager should default applies_to to [secret]"
  }

  assert {
    condition = jsonencode(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup) == jsonencode({
      name_prefix       = "nullplatform"
      project_id        = "example-project"
      replica_locations = []
    })
    error_message = "gcp-secret-manager setup should hold only project_id, name_prefix and replica_locations, with their defaults"
  }
}

run "gcp_secret_manager_overrides" {
  command = plan

  variables {
    type              = "gcp-secret-manager"
    project_id        = "example-project"
    name_prefix       = "np_params"
    replica_locations = ["us-east1", "us-west1"]
    applies_to        = ["secret", "non_secret"]
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.name_prefix == "np_params"
    error_message = "name_prefix override should be applied"
  }

  assert {
    condition     = jsonencode(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).setup.replica_locations) == jsonencode(["us-east1", "us-west1"])
    error_message = "replica_locations override should be applied"
  }

  assert {
    condition     = length(jsondecode(nullplatform_provider_config.parameter_store_configuration.attributes).sensibility.applies_to) == 2
    error_message = "applies_to override should be applied"
  }
}

run "gcp_secret_manager_requires_project_id" {
  command = plan

  variables {
    type = "gcp-secret-manager"
  }

  expect_failures = [var.project_id]
}

run "gcp_secret_manager_rejects_invalid_name_prefix" {
  command = plan

  variables {
    type        = "gcp-secret-manager"
    project_id  = "example-project"
    name_prefix = "np__params"
  }

  expect_failures = [var.name_prefix]
}

run "gcp_secret_manager_rejects_kms_key_id" {
  command = plan

  variables {
    type       = "gcp-secret-manager"
    project_id = "example-project"
    kms_key_id = "alias/example"
  }

  expect_failures = [var.kms_key_id]
}

run "gcp_settings_rejected_for_aws_types" {
  command = plan

  variables {
    type              = "aws-secrets-manager"
    project_id        = "example-project"
    name_prefix       = "nullplatform"
    replica_locations = ["us-east1"]
  }

  expect_failures = [var.project_id, var.name_prefix, var.replica_locations]
}

run "unknown_type_rejected" {
  command = plan

  variables {
    type = "hashicorp-vault"
  }

  expect_failures = [var.type]
}
