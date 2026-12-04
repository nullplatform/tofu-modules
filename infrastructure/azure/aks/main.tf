
data "azurerm_client_config" "current" {}

locals {
  pod_subnet = var.pod_subnet_id != null ? { id = var.pod_subnet_id } : null

  default_node_pools = {
    cluster_node_pool = {
      name                 = "nodepool"
      vm_size              = var.user_pool_vm_size
      auto_scaling_enabled = true
      min_count            = var.user_pool_min_count
      max_count            = var.user_pool_max_count
      #node_count           = 3
      # The upstream module calls this `zones`. `availability_zones` was silently
      # discarded -- Terraform drops attributes that are absent from an
      # object({...}) type instead of failing -- so this pool has been created
      # with no zone spread at all. See var.node_pool_zones.
      zones                       = var.node_pool_zones
      vnet_subnet                 = { id = var.vnet_subnet_id }
      pod_subnet                  = local.pod_subnet
      upgrade_settings            = { max_surge = "10%", drain_timeout_in_minutes = 0, node_soak_duration_in_minutes = 0 }
      temporary_name_for_rotation = "poolrot"
      node_count                  = null # same type as custom_node_pools; null equals unset upstream
      os_disk_size_gb             = null
      max_pods                    = null
      mode                        = null
      node_labels                 = null
      node_taints                 = null
    }
  }

  custom_node_pools = {
    for name, pool in coalesce(var.node_pools, {}) : name => {
      name                        = name
      vm_size                     = pool.vm_size
      auto_scaling_enabled        = pool.auto_scaling_enabled
      node_count                  = pool.auto_scaling_enabled ? null : pool.node_count
      min_count                   = pool.auto_scaling_enabled ? pool.min_count : null
      max_count                   = pool.auto_scaling_enabled ? pool.max_count : null
      os_disk_size_gb             = pool.os_disk_size_gb
      max_pods                    = pool.max_pods
      mode                        = pool.mode
      node_labels                 = pool.node_labels
      node_taints                 = pool.node_taints
      zones                       = pool.zones
      vnet_subnet                 = { id = var.vnet_subnet_id }
      pod_subnet                  = local.pod_subnet
      upgrade_settings            = { max_surge = "10%", drain_timeout_in_minutes = 0, node_soak_duration_in_minutes = 0 }
      temporary_name_for_rotation = "${substr(name, 0, 9)}rot"
    }
  }
}

#tfsec:ignore:azure-container-limit-authorized-ips
module "aks" {
  source  = "Azure/aks/azurerm"
  version = "11.0.0"
  ############################################
  # Core / Naming
  ############################################
  resource_group_name = var.resource_group_name
  location            = var.location
  cluster_name        = var.cluster_name
  prefix              = var.prefix
  node_resource_group = var.node_resource_group
  sku_tier            = var.sku_tier
  ############################################
  # Kubernetes version and upgrades
  ############################################

  kubernetes_version = var.kubernetes_version


  ############################################
  # API server and control plane
  ############################################

  api_server_authorized_ip_ranges = var.authorized_ip_ranges
  private_cluster_enabled         = var.private_cluster_enabled
  private_dns_zone_id             = var.private_dns_zone_id

  identity_type = local.create_cluster_identity ? "UserAssigned" : "SystemAssigned"
  identity_ids  = local.create_cluster_identity ? [azurerm_user_assigned_identity.cluster[0].id] : null

  ############################################
  # RBAC / AAD / OIDC / Workload Identity
  ############################################
  role_based_access_control_enabled = true
  rbac_aad_azure_rbac_enabled       = var.azure_rbac_enabled
  rbac_aad_admin_group_object_ids   = var.admin_group_object_ids
  rbac_aad_tenant_id                = data.azurerm_client_config.current.tenant_id
  local_account_disabled            = var.local_account_disabled
  workload_identity_enabled         = true
  oidc_issuer_enabled               = true

  ############################################
  # Virtual network
  ############################################
  vnet_subnet = {
    id = var.vnet_subnet_id
  }
  pod_subnet                 = local.pod_subnet
  network_plugin             = var.network_plugin
  network_plugin_mode        = var.network_plugin_mode
  network_policy             = var.network_policy
  net_profile_outbound_type  = var.outbound_type
  net_profile_pod_cidr       = var.pod_cidr
  net_profile_service_cidr   = var.service_cidr
  net_profile_dns_service_ip = var.dns_service_ip

  azure_policy_enabled            = var.azure_policy_enabled
  microsoft_defender_enabled      = var.microsoft_defender_enabled
  log_analytics_workspace_enabled = var.log_analytics_workspace_enabled
  log_analytics_workspace         = var.log_analytics_workspace

  ############################################
  # Agent (system) pool defaults
  ############################################
  agents_pool_name             = var.system_pool_name
  agents_size                  = var.system_pool_vm_size
  temporary_name_for_rotation  = "systempool"
  agents_pool_max_surge        = "10%"
  agents_availability_zones    = var.system_pool_zones
  agents_count                 = var.system_pool_node_count
  os_disk_size_gb              = var.system_pool_os_disk_size_gb
  agents_max_pods              = var.system_pool_max_pods
  only_critical_addons_enabled = var.system_pool_only_critical_addons

  ############################################
  # Node pools (user workloads)
  ############################################
  node_pools = var.node_pools == null ? local.default_node_pools : local.custom_node_pools

  # attach_acr null (default) keeps the legacy "attach iff acr_id is non-null" behaviour;
  # setting it true makes the for_each key set plan-stable when acr_id is known-after-apply.
  attached_acr_id_map = (var.attach_acr != null ? var.attach_acr : var.acr_id != null) ? { acr = var.acr_id } : {}
  # The node subnet is always needed. Anything else the cloud-provider has to
  # write into -- typically the subnet an internal load balancer is pinned to --
  # has to be passed in, or provisioning that LB fails with a 403 on
  # `virtualNetworks/subnets/read`.
  network_contributor_role_assigned_subnet_ids = local.create_cluster_identity ? {} : local.network_contributor_subnet_ids # identity.tf grants them otherwise

  ############################################
  # Tags
  ############################################
  tags = var.tags

  depends_on = [
    azurerm_role_assignment.cluster_network_contributor,
    azurerm_role_assignment.cluster_private_dns_zone_contributor,
  ]
}
