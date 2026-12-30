output "resource_group_name" {
  description = "The resource group of the managed identities (IAM.AZURE.RESOURCE_GROUP)"
  value       = var.resource_group_name
}

output "resource_group_id" {
  description = "The resource ID of the resource group of the managed identities"
  value       = local.resource_group_id
}

output "location" {
  description = "The location of the resource group, which new identities get when IAM.AZURE.LOCATION is not set"
  value       = local.resource_group_location
}

output "role_definition_id" {
  description = "The resource ID of the custom role assigned to the worker"
  value       = azurerm_role_definition.worker.role_definition_resource_id
}

output "role_assignment_id" {
  description = "The ID of the worker's role assignment on the resource group"
  value       = azurerm_role_assignment.worker.id
}

output "policy_definition_ids" {
  description = "The IDs of the policy definitions, keyed by identities and federated_credentials"
  value = {
    identities            = azurerm_policy_definition.identities.id
    federated_credentials = azurerm_policy_definition.federated_credentials.id
  }
}

output "policy_assignment_ids" {
  description = "The IDs of the policy assignments on the resource group, keyed by identities and federated_credentials"
  value = {
    identities            = azurerm_resource_group_policy_assignment.identities.id
    federated_credentials = azurerm_resource_group_policy_assignment.federated_credentials.id
  }
}
