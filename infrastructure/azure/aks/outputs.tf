output "cluster_name" {
  description = "The name of the AKS cluster"
  value       = module.aks.aks_name
}

output "host" {
  description = "The API server endpoint"
  value       = module.aks.host
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "The cluster CA certificate in base64"
  value       = module.aks.cluster_ca_certificate
  sensitive   = true
}

output "client_certificate" {
  description = "The client certificate for authentication"
  value       = module.aks.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "The client key for authentication"
  value       = module.aks.client_key
  sensitive   = true
}

output "admin_client_certificate" {
  description = "The admin client certificate for authentication"
  value       = try(module.aks.admin_client_certificate, null)
  sensitive   = true
}

output "admin_client_key" {
  description = "The admin client key for authentication"
  value       = try(module.aks.admin_client_key, null)
  sensitive   = true
}

output "admin_cluster_ca_certificate" {
  description = "The admin cluster CA certificate in base64"
  value       = try(module.aks.admin_cluster_ca_certificate, null)
  sensitive   = true
}

output "oidc_issuer_url" {
  description = "The URL of the cluster's OIDC issuer"
  value       = module.aks.oidc_issuer_url
}

output "node_resource_group" {
  description = "The name of the auto-generated resource group for AKS node resources"
  value       = module.aks.node_resource_group
}

output "cluster_id" {
  description = "The resource ID of the AKS cluster"
  value       = module.aks.aks_id
}

output "cluster_identity_principal_id" {
  description = "Principal ID of the control plane identity (the user-assigned one when user_assigned_identity_name is set)"
  value       = local.create_cluster_identity ? azurerm_user_assigned_identity.cluster[0].principal_id : try(module.aks.cluster_identity.principal_id, null)
}

output "kubelet_identity_object_id" {
  description = "Object ID of the kubelet identity, the one that pulls images"
  value       = try(module.aks.kubelet_identity[0].object_id, null)
}
