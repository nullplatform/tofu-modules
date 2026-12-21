output "configuration_id" {
  description = "ID of the place's configuration."
  value       = nullplatform_package_configuration.this.id
}

output "installation_id" {
  description = "ID of the installation the place was configured with: the one of the package nearest to nrn."
  value       = nullplatform_package_configuration.this.installation_id
}

output "nrn" {
  description = "NRN of the place."
  value       = nullplatform_package_configuration.this.nrn
}

output "dimensions" {
  description = "Dimensions of the place."
  value       = var.dimensions
}

output "version" {
  description = "Version of the package the place is configured with."
  value       = nullplatform_package_configuration.this.version
}

output "status" {
  description = "Where the place stands: active, failed or inactive. A failed place is configured again by the next apply."
  value       = nullplatform_package_configuration.this.status
}

output "message" {
  description = "Why configuring did not finish, as the platform or the package's task worded it. Empty when it finished."
  value       = nullplatform_package_configuration.this.message
}

output "resources" {
  description = "What configuring the place created or adopted: one entry per component of the package's manifest and per task of its hooks, with its resource_type, name, id and origin. The package owns them."
  value       = nullplatform_package_configuration.this.resources
}

output "outputs" {
  description = "What the package's own tasks answered while configuring the place, by the names the package chose."
  value       = nullplatform_package_configuration.this.outputs
}
