variable "worker_service_account" {
  description = "Kubernetes ServiceAccount the containers (k8s scope) worker runs as. It is the only principal allowed to manage the scopes' identity ServiceAccounts, and only those."
  type = object({
    name      = string
    namespace = string
  })

  validation {
    condition = alltrue([
      for v in [var.worker_service_account.name, var.worker_service_account.namespace] :
      can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", v)) && length(v) <= 63
    ])
    error_message = "worker_service_account.name and .namespace must be DNS-1123 labels."
  }
}

variable "cloud" {
  description = "Where the scopes run: gke (GKE Workload Identity, IAM.MODE gke) or aks (AKS workload identity, IAM.MODE azure). It sets the annotations the worker may put on a ServiceAccount: none on gke; azure.workload.identity/client-id on aks."
  type        = string

  validation {
    condition     = contains(["gke", "aks"], var.cloud)
    error_message = "cloud must be gke or aks."
  }
}

variable "identities" {
  description = "Identity ServiceAccounts the scopes create: application for the shared np-<application id>-<environment> (IAM.IDENTITY application), scope for np-scope-<scope id> (IAM.IDENTITY scope)."
  type        = list(string)
  default     = ["application", "scope"]

  validation {
    condition     = length(var.identities) > 0 && alltrue([for i in var.identities : contains(["application", "scope"], i)])
    error_message = "identities must hold application, scope or both."
  }
}

variable "namespace_labels" {
  description = "Labels a namespace must carry for the worker to manage identity ServiceAccounts in it. nullplatform/scopes labels the namespaces it creates nullplatform=true."
  type        = map(string)
  default     = { nullplatform = "true" }

  validation {
    condition     = length(var.namespace_labels) > 0
    error_message = "namespace_labels must hold at least one label."
  }
}

variable "extra_allowed_annotations" {
  description = "Annotation keys the worker may put on an identity ServiceAccount besides the cloud's own and kubectl.kubernetes.io/last-applied-configuration."
  type        = list(string)
  default     = []
}

variable "exempt_groups" {
  description = "Groups that may still create or change ServiceAccounts with the scopes' reserved names, for break-glass access."
  type        = list(string)
  default     = ["system:masters"]
}

variable "validation_actions" {
  description = "What the policies do with a request they refuse: [\"Deny\"] (default), or [\"Warn\", \"Audit\"] to roll them out first without refusing anything."
  type        = list(string)
  default     = ["Deny"]

  validation {
    condition     = length(var.validation_actions) > 0 && alltrue([for a in var.validation_actions : contains(["Deny", "Warn", "Audit"], a)]) && !(contains(var.validation_actions, "Deny") && contains(var.validation_actions, "Warn"))
    error_message = "validation_actions must hold Deny, Warn or Audit, and not both Deny and Warn."
  }
}

variable "release_name" {
  description = "Name of the Helm release that holds the policies."
  type        = string
  default     = "np-workload-identity-guardrails"
}

variable "release_namespace" {
  description = "Namespace of the Helm release record. The policies themselves are cluster-scoped. Keep it out of reach of the worker's RBAC where possible; the policies also stop the worker from changing Helm release records."
  type        = string
  default     = "kube-system"
}
