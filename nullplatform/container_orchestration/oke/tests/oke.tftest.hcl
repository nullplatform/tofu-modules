mock_provider "nullplatform" {}

variables {
  nrn          = "organization=myorg:account=myaccount"
  cluster_name = "my-oke-cluster"
  region       = "us-ashburn-1"
}

run "oke_provider_type" {
  command = plan

  assert {
    condition     = nullplatform_provider_config.oke_config.type == "oke"
    error_message = "Provider config type should be 'oke'"
  }

  assert {
    condition     = nullplatform_provider_config.oke_config.nrn == "organization=myorg:account=myaccount"
    error_message = "NRN should match input"
  }
}

run "attributes_with_defaults" {
  command = plan

  assert {
    condition = jsondecode(nullplatform_provider_config.oke_config.attributes) == {
      cluster = {
        id        = "my-oke-cluster"
        namespace = "nullplatform"
        location  = "us-ashburn-1"
      }
      gateway = {
        namespace    = "gateways"
        public_name  = "public-gateway"
        private_name = "private-gateway"
      }
      naming = {
        strategy = "qualified"
      }
    }
    error_message = "Attributes should only carry cluster, gateway and naming with their defaults"
  }
}

run "namespace_accepts_a_pattern" {
  command = plan

  variables {
    namespace_application_default = "{.namespace.slug}"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.oke_config.attributes).cluster.namespace == "{.namespace.slug}"
    error_message = "cluster.namespace should carry the pattern as is, for the scope to render it"
  }
}

run "with_dimensions" {
  command = plan

  variables {
    dimensions = {
      "Environment" = "production"
    }
  }

  assert {
    condition     = nullplatform_provider_config.oke_config.dimensions["Environment"] == "production"
    error_message = "Dimensions should contain Environment=production"
  }
}

run "naming_qualified_by_default" {
  command = plan

  assert {
    condition     = jsondecode(nullplatform_provider_config.oke_config.attributes).naming == { strategy = "qualified" }
    error_message = "Naming strategy should default to qualified"
  }
}

run "naming_qualified_strategy" {
  command = plan

  variables {
    naming_strategy = "qualified"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.oke_config.attributes).naming == { strategy = "qualified" }
    error_message = "naming should only carry the strategy"
  }
}

run "naming_custom_patterns" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "{.namespace.slug}-{.application.slug}-{.deployment.id}"
    naming_scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.oke_config.attributes).naming == {
      strategy           = "custom"
      deployment_pattern = "{.namespace.slug}-{.application.slug}-{.deployment.id}"
      scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
    }
    error_message = "naming should carry strategy and both patterns"
  }
}

run "naming_rejects_unknown_strategy" {
  command = plan

  variables {
    naming_strategy = "slugs"
  }

  expect_failures = [var.naming_strategy]
}

run "naming_rejects_invalid_deployment_pattern" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "{.application.slug}/{.deployment.id}"
  }

  expect_failures = [var.naming_deployment_pattern]
}

run "naming_rejects_invalid_scope_pattern" {
  command = plan

  variables {
    naming_strategy      = "custom"
    naming_scope_pattern = "{.scope.slug} {.scope.id}"
  }

  expect_failures = [var.naming_scope_pattern]
}

run "naming_accepts_deployment_pattern_at_length_limit" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  assert {
    condition     = length(jsondecode(nullplatform_provider_config.oke_config.attributes).naming.deployment_pattern) == 200
    error_message = "a 200-character deployment pattern should be accepted"
  }
}

run "naming_rejects_too_long_deployment_pattern" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.naming_deployment_pattern]
}

run "naming_rejects_too_long_scope_pattern" {
  command = plan

  variables {
    naming_strategy      = "custom"
    naming_scope_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.naming_scope_pattern]
}

run "service_to_service_absent_by_default" {
  command = plan

  assert {
    condition = nullplatform_provider_config.oke_config.attributes == jsonencode({
      cluster = {
        id        = "my-oke-cluster"
        location  = "us-ashburn-1"
        namespace = "nullplatform"
      }
      gateway = {
        namespace    = "gateways"
        private_name = "private-gateway"
        public_name  = "public-gateway"
      }
      naming = {
        strategy = "qualified"
      }
    })
    error_message = "gateway.service_to_service_enabled should not be sent when service_to_service_enabled is not set"
  }
}

run "service_to_service_enabled_is_sent" {
  command = plan

  variables {
    service_to_service_enabled = true
  }

  assert {
    condition = nullplatform_provider_config.oke_config.attributes == jsonencode({
      cluster = {
        id        = "my-oke-cluster"
        location  = "us-ashburn-1"
        namespace = "nullplatform"
      }
      gateway = {
        namespace                  = "gateways"
        private_name               = "private-gateway"
        public_name                = "public-gateway"
        service_to_service_enabled = true
      }
      naming = {
        strategy = "qualified"
      }
    })
    error_message = "gateway.service_to_service_enabled should be sent as a boolean"
  }
}

run "service_to_service_disabled_is_sent" {
  command = plan

  variables {
    service_to_service_enabled = false
  }

  assert {
    condition = nullplatform_provider_config.oke_config.attributes == jsonencode({
      cluster = {
        id        = "my-oke-cluster"
        location  = "us-ashburn-1"
        namespace = "nullplatform"
      }
      gateway = {
        namespace                  = "gateways"
        private_name               = "private-gateway"
        public_name                = "public-gateway"
        service_to_service_enabled = false
      }
      naming = {
        strategy = "qualified"
      }
    })
    error_message = "an explicit false should be sent, to turn the feature off over an inherited provider"
  }
}
