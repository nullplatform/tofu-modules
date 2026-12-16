variable "nrn" {
  description = "NRN where this parameter-storage instance (provider config) is anchored."
  type        = string
}

variable "type" {
  description = "Provider specification slug this configuration targets. Determines which default attribute shape is applied — see README for the supported types and their payloads."
  type        = string

  validation {
    condition     = contains(["aws-secrets-manager", "aws-parameter-store", "gcp-secret-manager"], var.type)
    error_message = "type must be one of: aws-secrets-manager, aws-parameter-store, gcp-secret-manager."
  }
}

variable "kms_key_id" {
  description = "AWS types only. Customer-managed KMS key ARN or alias. If empty, the service's AWS-managed key is used (aws/secretsmanager for aws-secrets-manager, alias/aws/ssm for aws-parameter-store)."
  type        = string
  default     = ""

  validation {
    condition     = var.type != "gcp-secret-manager" || var.kms_key_id == ""
    error_message = "kms_key_id does not apply when type is 'gcp-secret-manager'."
  }
}

variable "applies_to" {
  description = "Which parameters this backend stores: any of secret, non_secret. Defaults to the spec's own default for the type — [\"secret\"] for aws-secrets-manager and gcp-secret-manager, [\"non_secret\"] for aws-parameter-store."
  type        = list(string)
  default     = null

  validation {
    condition = var.applies_to == null || alltrue([
      for v in coalesce(var.applies_to, []) : contains(["secret", "non_secret"], v)
    ])
    error_message = "applies_to entries must be one of: secret, non_secret."
  }

  validation {
    condition     = var.applies_to == null || length(var.applies_to) > 0
    error_message = "applies_to must list at least one parameter kind when set."
  }
}

variable "tier" {
  description = "aws-parameter-store only. SSM parameter tier: Standard (free up to 10,000 parameters), Advanced (larger values, billed per parameter) or Intelligent-Tiering. Defaults to Standard."
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["Standard", "Advanced", "Intelligent-Tiering"], var.tier)
    error_message = "tier must be one of: Standard, Advanced, Intelligent-Tiering."
  }

  validation {
    condition     = var.type == "aws-parameter-store" || var.tier == null
    error_message = "tier only applies when type is 'aws-parameter-store'."
  }
}

variable "project_id" {
  description = "gcp-secret-manager only, and required for it. GCP project that holds the secrets."
  type        = string
  default     = null

  validation {
    condition     = var.type != "gcp-secret-manager" || try(length(trimspace(var.project_id)) > 0, false)
    error_message = "project_id is required when type is 'gcp-secret-manager'."
  }

  validation {
    condition     = var.type == "gcp-secret-manager" || var.project_id == null
    error_message = "project_id only applies when type is 'gcp-secret-manager'."
  }
}

variable "name_prefix" {
  description = "gcp-secret-manager only. Prefix of every secret id the backend creates: letters, digits, '_' and '-', without '__'. Defaults to nullplatform. Keep it fixed once values exist: the backend looks secrets up by it."
  type        = string
  default     = null

  validation {
    condition     = var.name_prefix == null || can(regex("^_?[A-Za-z0-9-]+(_[A-Za-z0-9-]+)*_?$", var.name_prefix))
    error_message = "name_prefix may hold only letters, digits, '_' and '-', and no '__'."
  }

  validation {
    condition     = var.type == "gcp-secret-manager" || var.name_prefix == null
    error_message = "name_prefix only applies when type is 'gcp-secret-manager'."
  }
}

variable "replica_locations" {
  description = "gcp-secret-manager only. Regions to replicate each secret to (user-managed replication). Empty or null (default) uses automatic replication."
  type        = list(string)
  default     = null

  validation {
    condition     = var.replica_locations == null || length(distinct(coalesce(var.replica_locations, []))) == length(coalesce(var.replica_locations, []))
    error_message = "replica_locations must not repeat a region."
  }

  validation {
    condition     = var.type == "gcp-secret-manager" || var.replica_locations == null
    error_message = "replica_locations only applies when type is 'gcp-secret-manager'."
  }
}

variable "dimensions" {
  description = "Dimension values for this instance (e.g. { environment = \"production\" })."
  type        = map(string)
  default     = {}
}
