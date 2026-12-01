variable "nrn" {
  description = "Nullplatform NRN (e.g., organization=X:account=Y:namespace=Z)"
  type        = string
}

variable "dimensions" {
  description = "Dimensions for the provider configuration"
  type        = map(any)
  default     = {}
}

variable "cluster_name" {
  description = "OKE cluster name"
  type        = string
}

variable "namespace_application_default" {
  description = "Default Kubernetes namespace for applications. Accepts a pattern the k8s scope renders per scope, e.g. {.namespace.slug} for one Kubernetes namespace per nullplatform namespace"
  type        = string
  default     = "nullplatform"
}

variable "region" {
  description = "OCI region where the OKE cluster is deployed"
  type        = string
}

variable "gateway_namespace" {
  description = "Kubernetes namespace where the gateway is deployed"
  type        = string
  default     = "gateways"
}

variable "public_gateway_name" {
  description = "Name of the public gateway"
  type        = string
  default     = "public-gateway"
}

variable "private_gateway_name" {
  description = "Name of the private gateway"
  type        = string
  default     = "private-gateway"
}

variable "service_to_service_enabled" {
  description = "Enable communication through cluster-local URLs. Each scope gets a URL like http://my-app-my-scope.nullplatform.svc.cluster.local:8080 that other apps in the same cluster can call without leaving it. Off by default"
  type        = bool
  default     = null
}

variable "service_to_service_mode" {
  description = "'shared' receives the requests on the private gateway, no extra pods. 'dedicated' uses a separate gateway reachable only from inside the cluster, and also accepts the short URL (my-app-my-scope.nullplatform). Must match how the gateway was installed in the cluster. Defaults to 'shared'"
  type        = string
  default     = ""
  validation {
    condition     = contains(["", "shared", "dedicated"], var.service_to_service_mode)
    error_message = "service_to_service_mode must be one of: shared, dedicated."
  }
}

variable "service_to_service_gateway_name" {
  description = "Gateway that receives the requests. Empty uses the default: the private gateway in 'shared' mode, gateway-in-cluster in 'dedicated' mode"
  type        = string
  default     = ""
  validation {
    condition     = var.service_to_service_gateway_name == "" || can(regex("^[a-z0-9]([-a-z0-9.]{0,251}[a-z0-9])?$", var.service_to_service_gateway_name))
    error_message = "service_to_service_gateway_name must be a lowercase DNS subdomain of up to 253 characters."
  }
}

variable "service_to_service_listener_prefix" {
  description = "The gateway has one listener per port, named '<prefix><port>'. Empty uses the default 'in-cluster-'"
  type        = string
  default     = ""
  validation {
    condition     = var.service_to_service_listener_prefix == "" || (length(var.service_to_service_listener_prefix) <= 50 && can(regex("^[a-z0-9][-a-z0-9]*$", var.service_to_service_listener_prefix)))
    error_message = "service_to_service_listener_prefix must be at most 50 lowercase letters, digits and '-', starting with a letter or digit."
  }
}

variable "service_to_service_cluster_domain" {
  description = "DNS domain of the cluster. Empty uses 'cluster.local'"
  type        = string
  default     = ""
  validation {
    condition     = var.service_to_service_cluster_domain == "" || can(regex("^[a-z0-9]([-a-z0-9.]{0,251}[a-z0-9])?$", var.service_to_service_cluster_domain))
    error_message = "service_to_service_cluster_domain must be a lowercase DNS subdomain of up to 253 characters."
  }
}

variable "service_to_service_name_pattern" {
  description = "Name the URL starts with, up to 63 characters. Empty uses {.application.slug}-{.scope.slug}. A scope keeps its name once created"
  type        = string
  default     = ""
  validation {
    condition     = var.service_to_service_name_pattern == "" || (length(var.service_to_service_name_pattern) <= 200 && can(regex("^[A-Za-z0-9.{}\\[\\]\"_-]+$", var.service_to_service_name_pattern)))
    error_message = "service_to_service_name_pattern must be at most 200 characters of letters, digits, and . { } [ ] \" _ -"
  }
}

variable "naming_strategy" {
  description = "How Kubernetes object names are built: 'ids' (e.g. d-123456-789012), 'qualified' (application and scope slugs) or 'custom' (the naming patterns). Existing objects are never renamed. Defaults to 'qualified'"
  type        = string
  default     = "qualified"
  validation {
    condition     = contains(["", "ids", "qualified", "custom"], var.naming_strategy)
    error_message = "naming_strategy must be one of: ids, qualified, custom."
  }
}

variable "naming_deployment_pattern" {
  description = "Name pattern for the objects a deployment creates (Deployment, Service, HPA, Secret, PodDisruptionBudget), e.g. {.application.slug}-{.scope.slug}-{.deployment.id}. Read only when naming_strategy is 'custom'"
  type        = string
  default     = ""
  validation {
    condition     = var.naming_deployment_pattern == "" || (length(var.naming_deployment_pattern) <= 200 && can(regex("^[A-Za-z0-9.{}\\[\\]\"_-]+$", var.naming_deployment_pattern)))
    error_message = "naming_deployment_pattern must be at most 200 characters of letters, digits, and . { } [ ] \" _ -"
  }
}

variable "naming_scope_pattern" {
  description = "Name pattern for the objects that outlive a deployment (Ingress, HTTPRoute, serving certificate), e.g. {.application.slug}-{.scope.slug}-{.scope.id}. Read only when naming_strategy is 'custom'. Only applies to scopes created after the change"
  type        = string
  default     = ""
  validation {
    condition     = var.naming_scope_pattern == "" || (length(var.naming_scope_pattern) <= 200 && can(regex("^[A-Za-z0-9.{}\\[\\]\"_-]+$", var.naming_scope_pattern)))
    error_message = "naming_scope_pattern must be at most 200 characters of letters, digits, and . { } [ ] \" _ -"
  }
}
