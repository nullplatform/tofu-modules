variable "name" {
  type        = string
  description = "Cluster name"
}

variable "ami_type" {
  type        = string
  description = "AMI type to use with the node"
  default     = "AL2023_x86_64_STANDARD"
}

variable "instance_types" {
  type        = string
  description = "Instance type to use"
  default     = "t3.medium"
}

variable "kubernetes_version" {
  # example: 1.36
  type        = string
  description = "No default: every install pins this deliberately — see VERSIONS.md. Kubernetes version of the EKS control plane, as major.minor. A default here would upgrade the control plane of every cluster that never set it the day the default moved, so the version is always the caller's decision."

  validation {
    condition     = var.kubernetes_version != "" && !contains(["latest", "main", "master"], lower(var.kubernetes_version))
    error_message = "kubernetes_version must be a non-empty fixed version, not empty and not a moving reference."
  }
}

variable "aws_vpc_vpc_id" {
  description = "VPC ID where the EKS cluster will be deployed"
  type        = string
}

variable "aws_subnets_private_ids" {
  description = "List of private subnet IDs for the EKS cluster and node groups"
  type        = list(string)
}

variable "access_entries" {
  description = "Map of access entries for the EKS cluster"
  type = map(object({
    principal_arn     = string
    user_name         = optional(string)
    kubernetes_groups = optional(list(string))
    type              = optional(string)

    policy_associations = optional(map(object({
      policy_arn = string
      access_scope = optional(object({
        type       = optional(string)
        namespaces = optional(list(string))
      }))
    })))
  }))
  default = {}
}

variable "use_auto_mode" {
  description = "Use EKS Auto Mode (true) or Managed Node Groups (false)"
  type        = bool
  default     = false
}

variable "auto_mode_node_pools" {
  description = "Node pools for Auto Mode. Valid values are 'general-purpose' and 'system'."
  type        = list(string)
  default     = ["general-purpose", "system"]

  validation {
    condition = alltrue([
      for pool in var.auto_mode_node_pools : contains(["general-purpose", "system"], pool)
    ])
    error_message = "auto_mode_node_pools must only contain 'general-purpose' and/or 'system'."
  }
}


variable "attach_cluster_primary_security_group" {
  description = "Attach cluster primary security group to node groups"
  type        = bool
  default     = true
}

variable "node_group_min_size" {
  description = "Minimum number of nodes in the managed node group"
  type        = number
  default     = 2
}

variable "ami_release_version" {
  description = <<-EOT
    Pin a specific AMI release version for the managed node group (e.g. "1.34.6-20260415").
    When null, the upstream module resolves the AMI based on use_latest_ami_release_version.
    Set this to a fixed value when reproducible AMIs are required (e.g. to avoid plan drift
    every time AWS publishes a new optimized AMI).
  EOT
  type        = string
  default     = null
}

variable "use_latest_ami_release_version" {
  description = <<-EOT
    If true, the upstream module looks up the latest AMI release version from the SSM
    parameter `/aws/service/eks/optimized-ami/.../recommended/release_version` on every plan,
    which surfaces drift whenever AWS publishes a new AMI. When null, defers to the upstream
    default (true in terraform-aws-modules/eks v21+). Set to false together with
    ami_release_version to pin the AMI to an explicit value.
  EOT
  type        = bool
  default     = null
}

variable "node_group_max_size" {
  description = "Maximum number of nodes in the managed node group"
  type        = number
  default     = 10
}

variable "node_group_desired_size" {
  description = "Desired number of nodes in the managed node group"
  type        = number
  default     = 2
}

variable "endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "endpoint_private_access" {
  description = "Whether the Amazon EKS private API server endpoint is enabled"
  type        = bool
  default     = false
}

variable "endpoint_public_access_cidrs" {
  description = "List of CIDR blocks allowed to access the public EKS API server endpoint"
  type        = list(string)
  default     = []
  validation {
    condition     = var.endpoint_public_access == false || length(var.endpoint_public_access_cidrs) > 0
    error_message = "endpoint_public_access_cidrs is required when endpoint_public_access is 'true'."
  }
}

variable "security_group_additional_rules" {
  description = "Whether to create additional security group rules for NLB health checks and HTTPS traffic"
  type        = bool
  default     = true
}

variable "additional_network_cidrs" {
  type        = list(string)
  description = "Additional CIDR blocks to allow in security group rules (e.g., peered VPC, on-premises network)."
  default     = []
}

variable "authentication_mode" {
  description = "Authentication mode for the EKS cluster. Valid values: CONFIG_MAP, API, API_AND_CONFIG_MAP."
  type        = string
  default     = "API_AND_CONFIG_MAP"

  validation {
    condition     = contains(["CONFIG_MAP", "API", "API_AND_CONFIG_MAP"], var.authentication_mode)
    error_message = "authentication_mode must be one of: CONFIG_MAP, API, API_AND_CONFIG_MAP."
  }
}

# ============================================================================
# Control Plane Logging
# ============================================================================

variable "enabled_log_types" {
  description = "List of EKS control plane log types to enable. Valid values: api, audit, authenticator, controllerManager, scheduler"
  type        = list(string)
  default     = []
}

variable "create_cloudwatch_log_group" {
  description = "Whether to create a CloudWatch log group for cluster logs. If false and logging is enabled, AWS creates it automatically but outside of Terraform management."
  type        = bool
  default     = true
}

variable "cloudwatch_log_group_retention_in_days" {
  description = "Number of days to retain log events in the CloudWatch log group"
  type        = number
  default     = 90
}

# ============================================================================
# Encryption
# ============================================================================

variable "encryption_config" {
  description = <<-EOT
    Encryption config for the EKS control plane (KMS encryption of Kubernetes
    secrets stored in etcd). Type matches the upstream
    `terraform-aws-modules/eks/aws` variable of the same name.

    Default `{}` (no `provider_key_arn`): the upstream module creates an
    auto-managed KMS key and uses it to encrypt etcd secrets — this matches
    the wrapper's pre-existing behavior and is what existing consumers
    already get today (no change after upgrading).

    Bring your own CMK (typically required by audit/compliance reviews):

        encryption_config = {
          provider_key_arn = aws_kms_key.eks_secrets.arn
        }

    When `provider_key_arn` is set, the wrapper automatically passes
    `create_kms_key = false` to the upstream module so the supplied ARN is
    used instead of an auto-generated key. (Without this, the upstream
    default `create_kms_key = true` would silently override the operator's
    ARN.)

    `resources` defaults to `["secrets"]` (the only resource EKS supports
    encrypting today) and rarely needs to be set explicitly.

    Note: the EKS cluster's `encryption_config` block is ForceNew. Switching
    a cluster from no-encryption to encryption (or changing `provider_key_arn`)
    after initial creation triggers a cluster replacement. Decide on the
    encryption strategy before the first `tofu apply`.
  EOT
  type = object({
    provider_key_arn = optional(string)
    resources        = optional(list(string), ["secrets"])
  })
  default = {}
  # Reject explicit `null` (codegen/AI-generated callers sometimes emit it
  # by accident, which would crash `create_kms_key = var.encryption_config
  # .provider_key_arn == null` with "Cannot access attribute on null value"
  # at plan time — a confusing error far from the cause). Omit the argument
  # or pass `{}` to use defaults.
  nullable = false
}

variable "aws_profile" {
  description = "Optional AWS CLI profile used by the kubernetes provider's exec plugin (`aws eks get-token`) to authenticate against the cluster. If empty, the default AWS credential chain (or the AWS_PROFILE environment variable) is used."
  type        = string
  default     = ""
}

# Pinned versions for the cluster addons this module installs. The version
# pinning policy (see VERSIONS.md) asks for every chart, image and ref to be
# explicit; addons were the one thing still resolved as "whatever is newest",
# so each release published by AWS showed up as drift in an unrelated plan.
#
#   addon_versions = {
#     vpc-cni    = "v1.23.1-eksbuild.1"
#     kube-proxy = "v1.34.6-eksbuild.25"
#   }
#
# Read the current values with:
#   aws eks describe-addon --cluster-name <cluster> --addon-name vpc-cni \
#     --query addon.addonVersion --output text
variable "addon_versions" {
  description = "Pinned EKS addon versions, keyed by addon name (aws-ebs-csi-driver, coredns, eks-pod-identity-agent, kube-proxy, vpc-cni). An addon left out keeps resolving to the most recent version, which surfaces as plan drift whenever AWS publishes a new build."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for name in keys(var.addon_versions) :
      contains(["aws-ebs-csi-driver", "coredns", "eks-pod-identity-agent", "kube-proxy", "vpc-cni"], name)
    ])
    error_message = "addon_versions only accepts the addons this module installs: aws-ebs-csi-driver, coredns, eks-pod-identity-agent, kube-proxy, vpc-cni."
  }
}

variable "enable_network_policy" {
  description = "Enforce Kubernetes NetworkPolicies through the vpc-cni addon. Without it EKS accepts NetworkPolicy objects and ignores them. Turning it on also starts enforcing any NetworkPolicy already in the cluster. Requires vpc-cni >= 1.14.0; does not apply to EKS Auto Mode."
  type        = bool
  default     = true
}
