###############################################################################
# REQUIRED VARIABLES
###############################################################################

variable "resource_group_name" {
  type        = string
  description = "The resource group that holds the managed identities of the scopes (IAM.AZURE.RESOURCE_GROUP of the k8s scope). Keep it for those identities only: the worker can change any identity in it that matches the policies"
}

variable "worker_principal_id" {
  type        = string
  description = "The principal (object) ID of the identity the containers worker runs as. It gets the custom role on the resource group and nothing else from this module"
}

variable "oidc_issuer_urls" {
  type        = list(string)
  description = "The OIDC issuer URLs of the clusters whose service accounts may sign in as the managed identities (az aks show --query oidcIssuerProfile.issuerUrl), compared as is, trailing slash included"

  validation {
    condition     = length(var.oidc_issuer_urls) > 0 && alltrue([for url in var.oidc_issuer_urls : startswith(url, "https://")])
    error_message = "oidc_issuer_urls needs at least one issuer, and every issuer must start with https://."
  }
}

###############################################################################
# OPTIONAL VARIABLES
###############################################################################

variable "create_resource_group" {
  type        = bool
  description = "Create the resource group. Set to false to use an existing one, which should hold no other managed identities"
  default     = true
}

variable "location" {
  type        = string
  description = "The Azure region of the resource group. Required when create_resource_group is true"
  default     = null
}

variable "name" {
  type        = string
  description = "Base name of the custom role and the policy definitions and assignments. Role names are unique in the tenant and policy definition names in the subscription: use a different one per resource group"
  default     = "nullplatform-scope-identities"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,40}$", var.name))
    error_message = "name must be 1 to 41 letters, digits or hyphens, starting with a letter or digit."
  }
}

variable "worker_reads_resource_group" {
  type        = bool
  description = "Let the worker read the resource group, which it does to learn the location of a new identity when IAM.AZURE.LOCATION is not set. Set to false when the scope sets IAM.AZURE.LOCATION"
  default     = true
}

variable "policy_effect" {
  type        = string
  description = "Effect of the policies on identities and federated credentials that do not follow the rules: Deny refuses the request, Audit only reports it (to roll out on a resource group that already has identities), Disabled turns them off. No default: choose one"

  validation {
    condition     = contains(["Deny", "Audit", "Disabled"], var.policy_effect)
    error_message = "policy_effect must be Deny, Audit or Disabled."
  }
}

variable "tags" {
  type        = map(string)
  description = "A mapping of tags to assign to the resource group when the module creates it"
  default     = {}
}

variable "allowed_namespaces" {
  type        = list(string)
  description = "Kubernetes namespaces the federated credentials' subject may name. Empty allows any namespace of the allowed clusters, leaving the namespace to the cluster's admission policies (commons/workload_identity_guardrails)"
  default     = []
}
