output "client_id" {
  description = "The client ID of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  description = "The principal ID of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "id" {
  description = "The resource ID of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.this.id
}

output "federated_credential_id" {
  description = "The ID of the federated identity credential; pass it as azure_federated_credential_id to commons/cert_manager and commons/external_dns"
  value       = azurerm_federated_identity_credential.this.id
}
