locals {
  create_cluster_identity = var.user_assigned_identity_name != null

  network_contributor_subnet_ids = merge(
    { subnet = var.vnet_subnet_id },
    var.pod_subnet_id != null ? { pod_subnet = var.pod_subnet_id } : {},
    var.additional_network_contributor_subnet_ids,
  )

  custom_private_dns_zone = var.private_dns_zone_id != null && can(regex("^/subscriptions/", var.private_dns_zone_id))
}

resource "azurerm_user_assigned_identity" "cluster" {
  count = local.create_cluster_identity ? 1 : 0

  name                = var.user_assigned_identity_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Granted before the cluster: AKS validates subnet and private DNS zone permissions at creation.
resource "azurerm_role_assignment" "cluster_network_contributor" {
  for_each = local.create_cluster_identity ? local.network_contributor_subnet_ids : {}

  scope                = each.value
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.cluster[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "cluster_private_dns_zone_contributor" {
  count = local.create_cluster_identity && local.custom_private_dns_zone ? 1 : 0

  scope                = var.private_dns_zone_id
  role_definition_name = "Private DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.cluster[0].principal_id
  principal_type       = "ServicePrincipal"
}
