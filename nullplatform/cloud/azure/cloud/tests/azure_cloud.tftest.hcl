mock_provider "nullplatform" {}

variables {
  nrn                             = "organization=myorg:account=myaccount"
  azure_resource_group_name       = "myorg-rg"
  private_dns_resource_group_name = "myorg-dns-rg"
}

run "azure_provider_type" {
  command = plan

  assert {
    condition     = nullplatform_provider_config.azure.type == "azure-configuration"
    error_message = "Provider config type should be 'azure-configuration'"
  }

  assert {
    condition     = nullplatform_provider_config.azure.nrn == "organization=myorg:account=myaccount"
    error_message = "NRN should match input"
  }
}

run "attributes_contain_resource_groups" {
  command = plan

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "myorg-rg")
    error_message = "Attributes should contain the resource group name"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "myorg-dns-rg")
    error_message = "Attributes should contain the private DNS resource group name"
  }
}

run "with_authentication_credentials" {
  command = plan

  variables {
    client_id       = "11111111-0000-0000-0000-000000000001"
    client_secret   = "dummy-secret-for-testing-purposes-only!"
    subscription_id = "22222222-0000-0000-0000-000000000002"
    tenant_id       = "33333333-0000-0000-0000-000000000003"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "11111111-0000-0000-0000-000000000001")
    error_message = "Attributes should contain the client_id when provided"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "22222222-0000-0000-0000-000000000002")
    error_message = "Attributes should contain the subscription_id when provided"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "33333333-0000-0000-0000-000000000003")
    error_message = "Attributes should contain the tenant_id when provided"
  }
}

run "without_authentication_credentials" {
  command = plan

  assert {
    condition     = !strcontains(nullplatform_provider_config.azure.attributes, "authentication")
    error_message = "Authentication key should be omitted entirely when no credentials provided (API never persists it)"
  }
}

run "partial_authentication_fails" {
  command = plan

  variables {
    client_id = "11111111-0000-0000-0000-000000000001"
    # client_secret, subscription_id, tenant_id omitted intentionally
  }

  expect_failures = [
    nullplatform_provider_config.azure,
  ]
}

run "with_domain_name" {
  command = plan

  variables {
    domain_name = "example.com"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "example.com")
    error_message = "Attributes should contain the domain name"
  }
}

run "with_private_domain" {
  command = plan

  variables {
    domain_name         = "example.com"
    private_domain_name = "internal.example.com"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.azure.attributes, "internal.example.com")
    error_message = "Attributes should contain the private domain name"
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
    condition     = nullplatform_provider_config.azure.dimensions["Environment"] == "production"
    error_message = "Dimensions should contain Environment=production"
  }
}

run "unset_private_domain_is_omitted" {
  command = plan

  variables {
    domain_name = "example.com"
  }

  assert {
    condition     = !contains(keys(jsondecode(nullplatform_provider_config.azure.attributes).networking), "private_dns_zone_name")
    error_message = "An unset private_domain_name should be omitted: the API rejects an empty private_dns_zone_name"
  }
}
