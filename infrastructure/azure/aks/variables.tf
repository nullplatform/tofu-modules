###############################################################################
# REQUIRED VARIABLES
###############################################################################

# Nothing in this module reads it, so tflint's terraform_unused_declarations
# flags it -- the subscription is selected by the caller's azurerm provider, and
# a module has no business declaring that provider. It is NOT removed: it is
# required (no default), so every caller passes it today and dropping it would
# break them all with "Unsupported argument". Whether the module should keep
# demanding a value it never sends anywhere is a separate, breaking change.
# tflint-ignore: terraform_unused_declarations
variable "subscription_id" {
  type        = string
  description = "The ID of the Azure subscription"
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group where the AKS cluster will be created"
}

variable "location" {
  type        = string
  description = "The Azure region where the AKS cluster will be deployed (e.g., eastus, westus2)"
}

variable "cluster_name" {
  type        = string
  description = "The name of the AKS cluster"
}

variable "vnet_subnet_id" {
  type        = string
  description = "The ID of the subnet where AKS nodes will be deployed"
}

variable "additional_network_contributor_subnet_ids" {
  type        = map(string)
  description = "Extra subnet IDs, keyed by an arbitrary stable name, where the cluster identity also needs Network Contributor. The node subnet is granted automatically; add an entry for any other subnet the cloud-provider must write into -- typically the one an internal load balancer is pinned to via service.beta.kubernetes.io/azure-load-balancer-internal-subnet, which otherwise fails to provision with a 403 on virtualNetworks/subnets/read."
  default     = {}
}

###############################################################################
# OPTIONAL VARIABLES - KUBERNETES CONFIGURATION
###############################################################################

variable "kubernetes_version" {
  # example: 1.32.7
  type        = string
  description = "No default: every install pins this deliberately — see VERSIONS.md. Kubernetes version of the AKS cluster, as major.minor.patch. A default here would upgrade the control plane of every cluster that never set it the day the default moved, so the version is always the caller's decision."

  validation {
    condition     = var.kubernetes_version != "" && !contains(["latest", "main", "master"], lower(var.kubernetes_version))
    error_message = "kubernetes_version must be a non-empty fixed version, not empty and not a moving reference."
  }
}

variable "prefix" {
  type        = string
  description = "The prefix for resources created by the AKS module"
  default     = "aks"
}

###############################################################################
# OPTIONAL VARIABLES - NODE POOLS
###############################################################################
#https://learn.microsoft.com/en-us/azure/virtual-machines/sizes
variable "system_pool_vm_size" {
  type        = string
  description = "The VM size for the system node pool (e.g., Standard_D2s_v4, Standard_D4s_v4)"
  default     = "Standard_D2s_v5"
}

variable "user_pool_vm_size" {
  type        = string
  description = "The VM size for the user node pool (e.g., Standard_D2s_v5, Standard_D4s_v5)"
  default     = "Standard_D2s_v5"
}

###############################################################################
# OPTIONAL VARIABLES - NETWORKING AND SECURITY
###############################################################################

variable "authorized_ip_ranges" {
  type        = set(string)
  description = "The set of authorized IP ranges allowed to access the Kubernetes API server"
  default     = null
}

variable "private_cluster_enabled" {
  type        = bool
  description = "Whether to enable private cluster mode (API server accessible only via the private network)"
  default     = false
}

###############################################################################
# OPTIONAL VARIABLES - IDENTITY AND RBAC
###############################################################################

###############################################################################
# OPTIONAL VARIABLES - TAGS AND METADATA
###############################################################################

variable "tags" {
  type        = map(string)
  description = "A mapping of tags to assign to the AKS cluster and related resources"
  default     = {}
}

# Same story: declared for tagging and naming, never actually merged into `tags`
# or any name, so tflint flags it. Folding it into the tags now would add a tag
# to every cluster already built by this module -- a diff for every consumer --
# and removing it would break the ones that pass it. Left as-is deliberately.
# tflint-ignore: terraform_unused_declarations
variable "environment" {
  type        = string
  description = "The environment name used for tagging and naming purposes"
  default     = "nullplatform"
}

###############################################################################
# OPTIONAL VARIABLES - ACR INTEGRATION
###############################################################################

variable "acr_id" {
  type        = string
  description = "The ID of the Azure Container Registry. If provided, AKS will be granted AcrPull role to pull images."
  default     = null
}

variable "attach_acr" {
  type        = bool
  description = "Whether to grant AKS the AcrPull role on acr_id. Null (default) preserves the legacy behaviour of attaching whenever acr_id is non-null. Set to true for a greenfield single-apply where acr_id is known only after apply (keeps the for_each key set plan-stable); set to false to disable."
  default     = null
}

# ==============================================================================
# Availability zones
#
# `node_pools` in the upstream module (Azure/aks/azurerm) declares the field as
# `zones`. This module passed `availability_zones`, and Terraform DISCARDS
# attributes that are absent from an object({...}) type rather than failing, so
# the value never reached Azure: pools created by this module have no zone
# spread. The system pool had no zones either -- upstream takes those through
# the top-level `agents_availability_zones`, which was never set.
#
# Both default to null, which is exactly what the clusters got until now, so
# existing deployments see no diff -- verified against a live cluster: the plan
# is byte-identical with the defaults, and setting them is what finally makes
# `zones` show up in the diff.
# ==============================================================================

variable "node_pool_zones" {
  description = <<-EOT
    Availability zones for the user node pool, e.g. ["1", "2", "3"].
    Null (default) leaves the pool unzoned. Set it deliberately on a live
    cluster: Azure treats a pool's zones as immutable, and upstream rotates the
    pool through `temporary_name_for_rotation` to honour the change.
  EOT
  type        = set(string)
  default     = null
}

# list, not set: upstream declares `agents_availability_zones` as list(string),
# while `node_pools.zones` is set(string). Matching each exactly avoids relying
# on an implicit conversion whose ordering is not guaranteed.
variable "system_pool_zones" {
  description = <<-EOT
    Availability zones for the system node pool, e.g. ["1", "2", "3"].
    Null (default) leaves the pool unzoned. Set it deliberately on a live
    cluster: Azure treats a pool's zones as immutable, and upstream rotates the
    pool through `temporary_name_for_rotation` to honour the change.
  EOT
  type        = list(string)
  default     = null
}

# ==============================================================================
# Node counts
#
# These were hardcoded (user pool min=1/max=5, system pool implicitly 2 via the
# upstream default). Hardcoding min=1 capped baseline HA: at rest the user pool
# runs a single node in a single zone, so zone spread only kicks in once
# autoscaling grows it. Exposing the counts lets a consumer set a multi-node
# floor that actually spans the zones above.
#
# Defaults equal the previous hardcoded values, so this is behaviour-preserving:
# existing consumers see no diff until they raise the floor deliberately.
# ==============================================================================

variable "user_pool_min_count" {
  description = "Minimum node count for the autoscaling user pool. Raise to >=2 (with node_pool_zones set) for a multi-zone baseline."
  type        = number
  default     = 1
}

variable "user_pool_max_count" {
  description = "Maximum node count for the autoscaling user pool."
  type        = number
  default     = 5
}

variable "system_pool_node_count" {
  description = "Fixed node count for the system pool. Defaults to 2, the upstream default this module relied on implicitly."
  type        = number
  default     = 2
}

###############################################################################
# OPTIONAL VARIABLES - CLUSTER ACCESS AND AUTHORIZATION
###############################################################################

variable "local_account_disabled" {
  type        = bool
  description = "Whether to disable the AKS local (certificate-based) admin accounts. Null (default) leaves the Azure default, which keeps them enabled. When true, Entra ID becomes the only way into the API server, so an authorization path must be configured as well — see azure_rbac_enabled and admin_group_object_ids."
  default     = null
}

variable "azure_rbac_enabled" {
  type        = bool
  description = "Whether Kubernetes authorization is delegated to Azure RBAC, so cluster access is granted with Azure role assignments such as 'Azure Kubernetes Service RBAC Cluster Admin'. Defaults to false, which keeps authorization inside Kubernetes RBAC."
  default     = false
  nullable    = false
}

variable "admin_group_object_ids" {
  type        = list(string)
  description = "Entra ID group object IDs whose members get cluster-admin through Kubernetes RBAC. The alternative to azure_rbac_enabled when authorization should stay in-cluster."
  default     = null
}

###############################################################################
# OPTIONAL VARIABLES - LANDING ZONE NETWORKING
###############################################################################

variable "outbound_type" {
  type        = string
  description = "Egress method for the cluster. loadBalancer (default) gives the cluster its own public egress IP. Use userDefinedRouting when the node subnet routes 0.0.0.0/0 to a hub firewall through a route table -- the usual landing-zone setup, where a public load balancer would make egress asymmetric and break."
  default     = "loadBalancer"
  nullable    = false

  validation {
    condition     = contains(["loadBalancer", "userDefinedRouting", "managedNATGateway", "userAssignedNATGateway"], var.outbound_type)
    error_message = "outbound_type must be one of: loadBalancer, userDefinedRouting, managedNATGateway, userAssignedNATGateway."
  }
}

variable "network_plugin" {
  type        = string
  description = "Network plugin: kubenet (default, upstream's) or azure (Azure CNI, required for overlay, pod subnets and Azure network policy)."
  default     = "kubenet"
  nullable    = false

  validation {
    condition     = contains(["kubenet", "azure", "none"], var.network_plugin)
    error_message = "network_plugin must be one of: kubenet, azure, none."
  }
}

variable "network_plugin_mode" {
  type        = string
  description = "Set to overlay for Azure CNI Overlay: pods get IPs from pod_cidr instead of the VNet, which keeps landing-zone address space small. Requires network_plugin = azure and no pod_subnet_id."
  default     = null

  validation {
    condition     = var.network_plugin_mode == null || var.network_plugin_mode == "overlay"
    error_message = "network_plugin_mode must be null or overlay."
  }
}

variable "network_policy" {
  type        = string
  description = "Network policy engine: azure, calico or cilium. Null (default) leaves network policies disabled."
  default     = null

  validation {
    condition     = var.network_policy == null || contains(["azure", "calico", "cilium"], var.network_policy)
    error_message = "network_policy must be null or one of: azure, calico, cilium."
  }
}

variable "pod_cidr" {
  type        = string
  description = "Pod CIDR for kubenet or Azure CNI Overlay. Null lets Azure pick its default (10.244.0.0/16). Must not overlap the VNet or anything routed through the hub."
  default     = null
}

variable "service_cidr" {
  type        = string
  description = "Kubernetes service CIDR. Null lets Azure pick its default. Set it, together with dns_service_ip, when the default range collides with landing-zone address space."
  default     = null
}

variable "dns_service_ip" {
  type        = string
  description = "IP of the cluster DNS service; must fall inside service_cidr. Null lets Azure pick it."
  default     = null
}

variable "pod_subnet_id" {
  type        = string
  description = "Subnet for pod IPs with Azure CNI dynamic IP allocation (pods get VNet IPs from a subnet separate from the nodes). Applied to the system pool and every user pool. Incompatible with network_plugin_mode = overlay."
  default     = null
}

variable "private_dns_zone_id" {
  type        = string
  description = "Private DNS zone for the API server of a private cluster. Null (default) lets AKS create one in the node resource group. In a landing zone the privatelink.<region>.azmk8s.io zone usually lives in a central subscription linked to the hub DNS: pass its resource ID here, together with user_assigned_identity_name, so the cluster registers itself in it and stays resolvable over VPN or ExpressRoute. System and None are also accepted."
  default     = null
}

variable "node_resource_group" {
  type        = string
  description = "Name of the node resource group AKS creates and manages (MC_*). Null (default) uses the Azure-generated name. Useful when landing-zone policies enforce resource group naming."
  default     = null
}

###############################################################################
# OPTIONAL VARIABLES - CONTROL PLANE IDENTITY
###############################################################################

variable "user_assigned_identity_name" {
  type        = string
  description = <<-EOT
    When set, the module creates a user-assigned managed identity with this name
    in resource_group_name and runs the control plane with it instead of a
    system-assigned identity. Its Network Contributor role on the node, pod and
    additional subnets, and Private DNS Zone Contributor on private_dns_zone_id,
    are granted BEFORE the cluster exists: AKS validates them at creation, so a
    custom private DNS zone or a UDR subnet fails to provision without them.
    Required when private_dns_zone_id is a resource ID. Changing it on a live
    cluster replaces the control plane identity.
  EOT
  default     = null
}

###############################################################################
# OPTIONAL VARIABLES - SECURITY AND OPERATIONS
###############################################################################

variable "sku_tier" {
  type        = string
  description = "Control plane tier: Free (default, no SLA), Standard (uptime SLA, recommended for production) or Premium (long-term support)."
  default     = "Free"
  nullable    = false

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be one of: Free, Standard, Premium."
  }
}

variable "azure_policy_enabled" {
  type        = bool
  description = "Whether to enable the Azure Policy add-on, which landing zones often require to enforce organisation-wide policies inside the cluster."
  default     = false
  nullable    = false
}

variable "microsoft_defender_enabled" {
  type        = bool
  description = "Whether to enable Microsoft Defender for Containers. Sends its data to the cluster's Log Analytics workspace, so it requires log_analytics_workspace_enabled = true (the workspace upstream creates, or the one passed in log_analytics_workspace)."
  default     = false
  nullable    = false
}

variable "log_analytics_workspace_enabled" {
  type        = bool
  description = "Whether the cluster is wired to a Log Analytics workspace (Container Insights and Defender). True is upstream's default, which creates a workspace and solution per cluster unless log_analytics_workspace is given. Set false to skip it entirely."
  default     = true
  nullable    = false
}

variable "log_analytics_workspace" {
  type = object({
    id                  = string
    name                = string
    location            = optional(string)
    resource_group_name = optional(string)
  })
  description = "Existing Log Analytics workspace to use instead of creating one -- typically the central workspace a landing zone mandates for Defender. Null (default) lets upstream create one when log_analytics_workspace_enabled is true."
  default     = null
}

###############################################################################
# OPTIONAL VARIABLES - NODE POOL SHAPE
###############################################################################

variable "system_pool_name" {
  type        = string
  description = "Name of the system node pool. Defaults to nodepool, upstream's default; changing it on a live cluster rotates the pool."
  default     = "nodepool"
  nullable    = false
}

variable "system_pool_os_disk_size_gb" {
  type        = number
  description = "OS disk size of the system pool nodes, in GB. Defaults to 50, upstream's default."
  default     = 50
  nullable    = false
}

variable "system_pool_max_pods" {
  type        = number
  description = "Maximum pods per system pool node. Null (default) uses the Azure default for the network plugin."
  default     = null
}

variable "system_pool_only_critical_addons" {
  type        = bool
  description = "Whether to taint the system pool with CriticalAddonsOnly=true:NoSchedule, so only system pods run on it and workloads go to the user pools."
  default     = null
}

variable "node_pools" {
  type = map(object({
    vm_size              = string
    node_count           = optional(number)
    auto_scaling_enabled = optional(bool, false)
    min_count            = optional(number)
    max_count            = optional(number)
    os_disk_size_gb      = optional(number)
    max_pods             = optional(number)
    mode                 = optional(string, "User")
    node_labels          = optional(map(string))
    node_taints          = optional(list(string))
    zones                = optional(set(string))
  }))
  description = <<-EOT
    User node pools, keyed by pool name (lowercase alphanumeric, at most 12
    characters). Null (default) keeps the single autoscaling pool driven by
    user_pool_vm_size, user_pool_min_count, user_pool_max_count and
    node_pool_zones. When set, it REPLACES that pool: every pool joins
    vnet_subnet_id (and pod_subnet_id when set). node_count is used when
    auto_scaling_enabled is false; min_count/max_count when it is true.
  EOT
  default     = null

  validation {
    condition     = var.node_pools == null || alltrue([for k in keys(var.node_pools) : can(regex("^[a-z][a-z0-9]{0,11}$", k))])
    error_message = "node_pools keys must be lowercase alphanumeric, start with a letter and be at most 12 characters (AKS pool name rules)."
  }

  validation {
    condition = var.node_pools == null || alltrue([
      for p in values(var.node_pools) :
      p.auto_scaling_enabled ? (p.min_count != null && p.max_count != null) : p.node_count != null
    ])
    error_message = "Each node pool needs min_count and max_count when auto_scaling_enabled is true, or node_count when it is false."
  }
}
