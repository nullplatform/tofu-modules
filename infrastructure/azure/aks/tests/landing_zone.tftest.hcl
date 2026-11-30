mock_provider "azurerm" {
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ManagedIdentity/userAssignedIdentities/test-cluster-uai"
      principal_id = "00000000-0000-0000-0000-000000000001"
    }
  }
}

override_module {
  target = module.aks
  outputs = {
    aks_id                 = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ContainerService/managedClusters/test-cluster"
    aks_name               = "test-cluster"
    host                   = "https://test-cluster.hcp.eastus.azmk8s.io:443"
    cluster_ca_certificate = ""
    client_certificate     = ""
    client_key             = ""
    oidc_issuer_url        = "https://eastus.oic.prod-aks.azure.com/tenant/cluster/"
    node_resource_group    = "MC_rg-test_test-cluster_eastus"
    cluster_identity       = { principal_id = "00000000-0000-0000-0000-000000000002" }
    kubelet_identity       = [{ object_id = "00000000-0000-0000-0000-000000000003" }]
  }
}

variables {
  subscription_id     = "00000000-0000-0000-0000-000000000000"
  resource_group_name = "rg-test"
  location            = "eastus"
  cluster_name        = "test-cluster"
  vnet_subnet_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/aks"
  kubernetes_version  = "1.32.7"
}

run "defaults_create_no_identity" {
  command = plan

  assert {
    condition     = length(azurerm_user_assigned_identity.cluster) == 0 && length(azurerm_role_assignment.cluster_network_contributor) == 0
    error_message = "Without user_assigned_identity_name the module must not create an identity or role assignments."
  }

  assert {
    condition     = output.cluster_identity_principal_id == "00000000-0000-0000-0000-000000000002"
    error_message = "Without user_assigned_identity_name the principal comes from the system-assigned identity."
  }
}

run "landing_zone_grants_before_cluster" {
  command = plan

  variables {
    user_assigned_identity_name = "test-cluster-uai"
    private_cluster_enabled     = true
    private_dns_zone_id         = "/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.eastus.azmk8s.io"
    outbound_type               = "userDefinedRouting"
    network_plugin              = "azure"
    network_plugin_mode         = "overlay"
    network_policy              = "azure"
    additional_network_contributor_subnet_ids = {
      lb = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/lb"
    }
    node_pools = {
      infra = {
        vm_size     = "Standard_D4s_v5"
        node_count  = 1
        node_labels = { tier = "infra" }
      }
    }
  }

  assert {
    condition     = length(azurerm_user_assigned_identity.cluster) == 1
    error_message = "user_assigned_identity_name must create the control plane identity."
  }

  assert {
    condition     = toset(keys(azurerm_role_assignment.cluster_network_contributor)) == toset(["subnet", "lb"])
    error_message = "The identity needs Network Contributor on the node subnet and every additional subnet."
  }

  assert {
    condition     = length(azurerm_role_assignment.cluster_private_dns_zone_contributor) == 1
    error_message = "A custom private DNS zone needs Private DNS Zone Contributor for the identity."
  }

  assert {
    condition     = local.custom_node_pools["infra"].node_count == 1 && local.custom_node_pools["infra"].min_count == null
    error_message = "A fixed-size pool must send node_count and no min/max."
  }
}

run "system_dns_zone_needs_no_grant" {
  command = plan

  variables {
    user_assigned_identity_name = "test-cluster-uai"
    private_cluster_enabled     = true
    private_dns_zone_id         = "System"
  }

  assert {
    condition     = length(azurerm_role_assignment.cluster_private_dns_zone_contributor) == 0
    error_message = "private_dns_zone_id = System has no zone to grant on."
  }
}

run "rejects_custom_zone_without_identity" {
  command = plan

  variables {
    private_cluster_enabled = true
    private_dns_zone_id     = "/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.eastus.azmk8s.io"
  }

  expect_failures = [terraform_data.validations]
}

run "rejects_overlay_without_azure_cni" {
  command = plan

  variables {
    network_plugin_mode = "overlay"
  }

  expect_failures = [terraform_data.validations]
}

run "rejects_defender_without_workspace" {
  command = plan

  variables {
    microsoft_defender_enabled      = true
    log_analytics_workspace_enabled = false
  }

  expect_failures = [terraform_data.validations]
}

run "rejects_invalid_pool_name" {
  command = plan

  variables {
    node_pools = {
      "Infra-Pool" = { vm_size = "Standard_D4s_v5", node_count = 1 }
    }
  }

  expect_failures = [var.node_pools]
}
