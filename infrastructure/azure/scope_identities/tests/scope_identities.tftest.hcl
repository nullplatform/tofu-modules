mock_provider "azurerm" {
  mock_resource "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-identities"
    }
  }

  mock_data "azurerm_resource_group" {
    defaults = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-existing"
      location = "westus2"
    }
  }

  mock_resource "azurerm_role_definition" {
    defaults = {
      role_definition_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/roleDefinitions/00000000-0000-0000-0000-000000000001"
    }
  }

  mock_resource "azurerm_policy_definition" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/test"
    }
  }
}

variables {
  resource_group_name = "rg-identities"
  location            = "eastus2"
  worker_principal_id = "00000000-0000-0000-0000-000000000002"
  oidc_issuer_urls    = ["https://oidc.example.com/00000000-0000-0000-0000-000000000000/"]
  policy_effect       = "Deny"
}

run "creates_resource_group_and_assigns_the_role_on_it" {
  command = apply

  assert {
    condition     = length(azurerm_resource_group.this) == 1 && azurerm_resource_group.this[0].location == "eastus2"
    error_message = "the resource group must be created in location"
  }

  assert {
    condition     = azurerm_role_assignment.worker.scope == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-identities"
    error_message = "the role must be assigned on the resource group only"
  }

  assert {
    condition     = azurerm_role_assignment.worker.principal_id == "00000000-0000-0000-0000-000000000002"
    error_message = "the role must be assigned to worker_principal_id"
  }

  assert {
    condition     = tolist(azurerm_role_definition.worker.assignable_scopes) == tolist(["/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-identities"])
    error_message = "the role must be assignable on the resource group only"
  }
}

run "role_has_only_managed_identity_actions" {
  command = plan

  assert {
    condition = toset(one(azurerm_role_definition.worker.permissions).actions) == toset([
      "Microsoft.ManagedIdentity/userAssignedIdentities/read",
      "Microsoft.ManagedIdentity/userAssignedIdentities/write",
      "Microsoft.ManagedIdentity/userAssignedIdentities/delete",
      "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/read",
      "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/write",
      "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/delete",
      "Microsoft.Resources/subscriptions/resourceGroups/read",
    ])
    error_message = "the role must hold the managed identity actions and the resource group read only"
  }

  assert {
    condition     = length([for a in one(azurerm_role_definition.worker.permissions).actions : a if startswith(lower(a), "microsoft.authorization/")]) == 0
    error_message = "the role must not hold any Microsoft.Authorization action"
  }
}

run "resource_group_read_can_be_left_out" {
  command = plan

  variables {
    worker_reads_resource_group = false
  }

  assert {
    condition     = !contains(one(azurerm_role_definition.worker.permissions).actions, "Microsoft.Resources/subscriptions/resourceGroups/read")
    error_message = "worker_reads_resource_group = false must leave the resource group read out"
  }

  assert {
    condition     = length(one(azurerm_role_definition.worker.permissions).actions) == 6
    error_message = "only the six managed identity actions must remain"
  }
}

run "uses_an_existing_resource_group" {
  command = apply

  variables {
    create_resource_group = false
    resource_group_name   = "rg-existing"
    location              = null
  }

  assert {
    condition     = length(azurerm_resource_group.this) == 0
    error_message = "no resource group must be created"
  }

  assert {
    condition     = azurerm_role_assignment.worker.scope == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-existing"
    error_message = "the role must be assigned on the existing resource group"
  }

  assert {
    condition     = output.location == "westus2"
    error_message = "location must come from the existing resource group"
  }
}

run "location_required_when_creating_the_resource_group" {
  command = plan

  variables {
    location = null
  }

  expect_failures = [azurerm_resource_group.this]
}

run "policies_deny_by_default_and_get_the_issuers" {
  command = apply

  assert {
    condition     = jsondecode(azurerm_resource_group_policy_assignment.identities.parameters).effect.value == "Deny"
    error_message = "the identities policy must deny by default"
  }

  assert {
    condition     = jsondecode(azurerm_resource_group_policy_assignment.federated_credentials.parameters).effect.value == "Deny"
    error_message = "the federated credentials policy must deny by default"
  }

  assert {
    condition     = jsondecode(azurerm_resource_group_policy_assignment.federated_credentials.parameters).allowedIssuers.value == ["https://oidc.example.com/00000000-0000-0000-0000-000000000000/"]
    error_message = "the federated credentials policy must get oidc_issuer_urls"
  }

  assert {
    condition     = azurerm_resource_group_policy_assignment.identities.resource_group_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-identities"
    error_message = "the policies must be assigned on the resource group"
  }
}

run "policy_effect_can_be_audit" {
  command = apply

  variables {
    policy_effect = "Audit"
  }

  assert {
    condition     = jsondecode(azurerm_resource_group_policy_assignment.identities.parameters).effect.value == "Audit" && jsondecode(azurerm_resource_group_policy_assignment.federated_credentials.parameters).effect.value == "Audit"
    error_message = "policy_effect must reach both assignments"
  }
}

run "policy_effect_is_validated" {
  command = plan

  variables {
    policy_effect = "deny"
  }

  expect_failures = [var.policy_effect]
}

run "issuers_are_required" {
  command = plan

  variables {
    oidc_issuer_urls = []
  }

  expect_failures = [var.oidc_issuer_urls]
}

run "identities_policy_checks_name_and_tags" {
  command = plan

  assert {
    condition     = strcontains(azurerm_policy_definition.identities.policy_rule, "np-*") && strcontains(azurerm_policy_definition.identities.policy_rule, "np-scope-*")
    error_message = "the identities policy must check the np- and np-scope- names"
  }

  assert {
    condition     = strcontains(azurerm_policy_definition.identities.policy_rule, "tags['scope_id']") && strcontains(azurerm_policy_definition.identities.policy_rule, "tags['application_id']") && strcontains(azurerm_policy_definition.identities.policy_rule, "tags['nullplatform']")
    error_message = "the identities policy must check the nullplatform, application_id and scope_id tags"
  }

  assert {
    condition     = jsondecode(azurerm_policy_definition.identities.policy_rule).if.allOf[0].equals == "Microsoft.ManagedIdentity/userAssignedIdentities"
    error_message = "the identities policy must apply to user-assigned identities"
  }
}

run "federated_credentials_policy_ties_subject_to_the_identity" {
  command = plan

  assert {
    condition     = jsondecode(azurerm_policy_definition.federated_credentials.policy_rule).if.allOf[0].equals == "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials"
    error_message = "the federated credentials policy must apply to federated credentials"
  }

  assert {
    condition     = strcontains(azurerm_policy_definition.federated_credentials.policy_rule, "first(split(field('fullName'), '/'))")
    error_message = "the subject must be compared with the name of the parent identity"
  }

  assert {
    condition     = strcontains(azurerm_policy_definition.federated_credentials.policy_rule, "api://AzureADTokenExchange") && strcontains(azurerm_policy_definition.federated_credentials.policy_rule, "claimsMatchingExpression")
    error_message = "the federated credentials policy must check the audience and refuse claims matching expressions"
  }
}

run "name_is_validated" {
  command = plan

  variables {
    name = "not a valid name"
  }

  expect_failures = [var.name]
}

# The namespace allowlist reaches the credential policy; empty allows any.
run "allowed_namespaces" {
  command = plan

  variables {
    allowed_namespaces = ["nullplatform"]
  }

  assert {
    condition     = jsondecode(azurerm_resource_group_policy_assignment.federated_credentials.parameters).allowedNamespaces.value == ["nullplatform"]
    error_message = "allowed_namespaces should reach the credential policy"
  }
}
