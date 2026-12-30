variable "nullplatform_base_helm_version" {
  # example: 2.44.0
  description = "No default: every install pins this deliberately — see VERSIONS.md. Helm chart version for the nullplatform base."
  type        = string

  validation {
    condition     = var.nullplatform_base_helm_version != "" && !contains(["latest", "main", "master"], lower(var.nullplatform_base_helm_version))
    error_message = "nullplatform_base_helm_version must be a non-empty fixed version, not empty and not a moving reference."
  }
}

variable "nullplatform_base_helm_repository" {
  description = "Helm repository the base chart is installed from, e.g. a private mirror. Null installs nullplatform_base_helm_chart as a local path instead, for testing an unreleased chart; nullplatform_base_helm_version must then be the version in its Chart.yaml, and is not checked against the features it needs."
  type        = string
  default     = "https://nullplatform.github.io/helm-charts"
}

variable "nullplatform_base_helm_chart" {
  description = "Base chart name in nullplatform_base_helm_repository, or a path to the chart directory when nullplatform_base_helm_repository is null."
  type        = string
  default     = "nullplatform-base"
  nullable    = false
}

variable "namespace" {
  description = "Kubernetes namespace where the agent runs."
  type        = string
  default     = "nullplatform-tools"
}

# Deprecated, no-op. The base chart only used the API key to build the
# nullplatform-secret Secret for the control plane agent sidecar it no longer
# runs (helm-charts ddf5332); nothing in the chart mounts that Secret. Kept so
# existing callers keep planning; remove it from your configuration.
variable "np_api_key" {
  type        = string
  sensitive   = true
  default     = null
  description = "Deprecated, ignored: the base chart no longer needs an API key. The agent's key is api_key in nullplatform/agent."
}

variable "k8s_provider" {
  type        = string
  description = "Cloud provider (eks, gke, aks, oke, aro, or generic for non-managed/on-premise clusters)."
  validation {
    condition     = contains(["eks", "gke", "aks", "oke", "aro", "generic"], var.k8s_provider)
    error_message = "k8s_provider must be one of: eks, gke, aks, oke, aro and generic"
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region where resources will be deployed."
  default     = "us-east-1"
}

variable "install_gateway_v2_crd" {
  type        = bool
  description = "Install/reconcile the Gateway API CRDs (see gateway_api_crd_ref) via the base chart's pre-install/pre-upgrade Job. Defaults to true so CRDs actually track gateway_api_crd_ref instead of staying frozen at whatever was present on first install — matches the base chart's own default. Safe on chart versions before global.gatewayApiCrdRef too: those only install when the CRD is missing, so pre-existing CRDs from another source are left untouched."
  default     = true
}

variable "gateway_api_crd_ref" {
  type        = string
  description = "Git ref (tag or commit) of kubernetes-sigs/gateway-api to install when install_gateway_v2_crd is true. Ignored on chart versions older than the one that introduced global.gatewayApiCrdRef. Default (v1.6.0) matches what Istio 1.31 builds against; re-check istio.io's version-pinned docs when bumping Istio. Istio 1.30's own release notes warn that upgrading without also upgrading these CRDs leaves TLSRoute/ReferenceGrant invisible to istiod."
  default     = "v1.6.0"
}

############################################
# TLS
############################################

variable "tls_required" {
  type        = bool
  description = "Whether TLS is required."
  default     = true
}

############################################
# Gateway
############################################

variable "gateway_enabled" {
  type        = bool
  description = "Enable the HTTP gateway."
  default     = false
}

variable "gateway_internal_enabled" {
  type        = bool
  description = "Enable the internal (private) gateway."
  default     = true
}

variable "gateway_public_enabled" {
  type        = bool
  description = "Enable the public gateway."
  default     = true
}

variable "gateway_public_name" {
  type        = string
  description = "Name of the public Gateway resource created by the chart. Must match the gateway name the nullplatform agent resolves from container-orchestration.gateway.public_name (e.g. 'internet-facing' on AKS), otherwise HTTPRoutes are created with an unresolvable parentRef. Defaults to 'gateway-public' for backward compatibility: changing it on an existing install recreates the Gateway and orphans every HTTPRoute referencing the old name, causing a traffic outage until routes are regenerated."
  default     = "gateway-public"
}

variable "internal_azure_load_balancer_subnet" {
  description = "Name of the subnet for the internal gateway's Azure load balancer. Empty by default, in which case Azure picks the subnet automatically. Must be the subnet's resource name (e.g. \"subnet-4\"), not the key it has in a subnets_definition map."
  type        = string
  default     = ""
}

variable "gateway_public_load_balancer_type" {
  type        = string
  description = "Load balancer type for the public gateway. Use 'internal' for Cloudflare Tunnel / VPN setups where public access is proxied through the private network. Use 'external' for direct internet exposure."
  default     = "external"
  validation {
    condition     = contains(["internal", "external"], var.gateway_public_load_balancer_type)
    error_message = "Must be 'internal' or 'external'."
  }
}

variable "gateway_public_azure_load_balancer_subnet" {
  type        = string
  description = "Name of the subnet for the public gateway's internal Azure load balancer. Only applied when gateway_public_load_balancer_type is 'internal'; empty by default, in which case Azure picks the subnet automatically."
  default     = ""
}

variable "gateway_use_cluster_ip" {
  description = ""
  type        = bool
  default     = false
}


variable "gateway_public_aws_dns_name" {
  description = ""
  type        = string
  default     = ""
}
variable "gateway_private_aws_dns_name" {
  description = ""
  type        = string
  default     = ""
}

variable "gateway_in_cluster_ports" {
  type        = list(number)
  description = "Ports of the in-cluster HTTP listeners (in-cluster-<port>, *.svc.cluster.local) on the private gateway, for service-to-service traffic between k8s scopes. Must cover every HTTP port the apps expose. Requires a nullplatform-base chart with gateway.inCluster support."
  default     = [8080]
  validation {
    condition     = length(var.gateway_in_cluster_ports) > 0 && length(distinct(var.gateway_in_cluster_ports)) == length(var.gateway_in_cluster_ports) && alltrue([for p in var.gateway_in_cluster_ports : p == floor(p) && p >= 1 && p <= 65535 && !contains([443, 15000, 15001, 15004, 15006, 15008, 15009, 15020, 15021, 15090], p)])
    error_message = "Ports must be a non-empty list of unique integers in 1-65535, excluding 443 and Istio's reserved 15000, 15001, 15004, 15006, 15008, 15009, 15020, 15021, 15090."
  }
}

variable "gateway_in_cluster_route_ownership" {
  type        = bool
  description = "Only for nullplatform_base_helm_version 2.47.x, ignored from 2.48.0 (see gateway_in_cluster_route_attachment): deny routes on the private gateway that take another namespace's *.svc.cluster.local hostnames. Needs Kubernetes >= 1.30; set false on older clusters."
  default     = true
  nullable    = false
  validation {
    condition = var.gateway_in_cluster_route_ownership || var.nullplatform_base_helm_repository == null || (
      can(regex("^\\d+\\.\\d+\\.\\d+", var.nullplatform_base_helm_version)) &&
      try(
        tonumber(split(".", var.nullplatform_base_helm_version)[0]) > 2 ||
        (tonumber(split(".", var.nullplatform_base_helm_version)[0]) == 2 && tonumber(split(".", var.nullplatform_base_helm_version)[1]) >= 47),
        false
      )
    )
    error_message = "gateway_in_cluster_route_ownership = false needs nullplatform_base_helm_version 2.47.0 or later. A local chart (nullplatform_base_helm_repository = null) is not checked."
  }
}

variable "gateway_in_cluster_route_attachment" {
  type        = string
  description = "Routes that reach the in-cluster listeners (sectionName in-cluster-*, or none on the private gateway) from users or namespaces outside gateway_route_attachment_*: Deny (default), Warn or Disabled. Deny and Warn need Kubernetes >= 1.30. Requires nullplatform_base_helm_version >= 2.48.0 for anything but Deny."
  default     = "Deny"
  nullable    = false
  validation {
    condition     = contains(["Warn", "Deny", "Disabled"], var.gateway_in_cluster_route_attachment)
    error_message = "gateway_in_cluster_route_attachment must be Warn, Deny or Disabled."
  }
  validation {
    condition = var.gateway_in_cluster_route_attachment == "Deny" || var.nullplatform_base_helm_repository == null || (
      can(regex("^\\d+\\.\\d+\\.\\d+", var.nullplatform_base_helm_version)) &&
      try(
        tonumber(split(".", var.nullplatform_base_helm_version)[0]) > 2 ||
        (tonumber(split(".", var.nullplatform_base_helm_version)[0]) == 2 && tonumber(split(".", var.nullplatform_base_helm_version)[1]) >= 48),
        false
      )
    )
    error_message = "gateway_in_cluster_route_attachment other than Deny needs nullplatform_base_helm_version 2.48.0 or later. A local chart (nullplatform_base_helm_repository = null) is not checked."
  }
}

variable "gateway_route_attachment_enforcement" {
  type        = string
  description = "What happens when a user not in gateway_route_attachment_service_accounts or gateway_route_attachment_allowed_users attaches a route to the platform gateways: Warn, Deny (needs Kubernetes >= 1.30) or Disabled. Requires nullplatform_base_helm_version >= 2.47.0 for anything but Warn."
  default     = "Warn"
  nullable    = false
  validation {
    condition     = contains(["Warn", "Deny", "Disabled"], var.gateway_route_attachment_enforcement)
    error_message = "gateway_route_attachment_enforcement must be Warn, Deny or Disabled."
  }
  validation {
    condition = (var.gateway_route_attachment_enforcement == "Warn" && length(var.gateway_route_attachment_allowed_users) == 0 && length(var.gateway_route_attachment_service_accounts) == 1 && var.gateway_route_attachment_service_accounts[0].name == "nullplatform-agent" && coalesce(var.gateway_route_attachment_service_accounts[0].namespace, var.namespace) == var.namespace) || var.nullplatform_base_helm_repository == null || (
      can(regex("^\\d+\\.\\d+\\.\\d+", var.nullplatform_base_helm_version)) &&
      try(
        tonumber(split(".", var.nullplatform_base_helm_version)[0]) > 2 ||
        (tonumber(split(".", var.nullplatform_base_helm_version)[0]) == 2 && tonumber(split(".", var.nullplatform_base_helm_version)[1]) >= 47),
        false
      )
    )
    error_message = "gateway_route_attachment_enforcement, gateway_route_attachment_service_accounts and gateway_route_attachment_allowed_users need nullplatform_base_helm_version 2.47.0 or later. A local chart (nullplatform_base_helm_repository = null) is not checked."
  }
}

variable "gateway_route_attachment_service_accounts" {
  type = list(object({
    name      = string
    namespace = optional(string)
  }))
  description = "ServiceAccounts allowed to attach routes to the platform gateways: the agent's and those of workers that create routes (scopes, exposers). namespace defaults to var.namespace. Requires nullplatform_base_helm_version >= 2.47.0 to change it."
  default     = [{ name = "nullplatform-agent" }]
  nullable    = false
  validation {
    condition     = alltrue([for sa in var.gateway_route_attachment_service_accounts : can(regex("^[a-z0-9]([-a-z0-9.]*[a-z0-9])?$", sa.name)) && (sa.namespace == null || can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", sa.namespace)))])
    error_message = "gateway_route_attachment_service_accounts: name and namespace must be Kubernetes names."
  }
}

variable "gateway_route_attachment_allowed_users" {
  type        = list(string)
  description = "Users that are not ServiceAccounts allowed to attach routes to the platform gateways (see gateway_route_attachment_service_accounts)."
  default     = []
  nullable    = false
}

variable "gateway_additional" {
  description = <<-EOT
    Extra gateways the base chart creates in the gateway namespace besides the internal (gateway-private) and public
    ones. Each gets the same Gateway, 80->443 redirect HTTPRoute, HPA and PDB. Scopes attach their routes to them
    through additional_private_gateways / additional_public_gateways in nullplatform/container_orchestration.
    Only name is required. load_balancer_type defaults to "internal"; the TLS secret follows it (wildcard-tls-internal
    for internal, wildcard-tls for external) unless tls_secret_name is set. aws.name, the load balancer's name in AWS,
    defaults to name: changing it on an existing gateway replaces its load balancer, address and DNS name.
    Requires nullplatform_base_helm_version >= 2.46.0; older charts ignore the list.
  EOT
  type = list(object({
    name               = string
    enabled            = optional(bool, true)
    load_balancer_type = optional(string, "internal")
    tls_secret_name    = optional(string, "")
    addresses = optional(list(object({
      type  = optional(string, "IPAddress")
      value = string
    })), [])
    autoscaling = optional(object({
      min_replicas = optional(number, 2)
      max_replicas = optional(number, 10)
    }), {})
    aws = optional(object({
      name              = optional(string)
      security_group_id = optional(string, "")
      dns_name          = optional(string, "")
    }), {})
    azure = optional(object({
      subnet = optional(string, "")
      nsg_id = optional(string, "")
    }), {})
    gcp = optional(object({
      firewall_name = optional(string, "")
    }), {})
    oci = optional(object({
      subnet                        = optional(string, "")
      security_list_management_mode = optional(string, "")
      network_security_group_ids    = optional(string, "")
    }), {})
  }))
  default = []

  validation {
    condition = alltrue([for gw in var.gateway_additional :
      can(regex("^[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?$", gw.name))
    ])
    error_message = "gateway_additional: each name must be a lowercase DNS label (up to 63 characters)."
  }

  validation {
    condition = length(distinct([for gw in var.gateway_additional : gw.name])) == length(var.gateway_additional) && alltrue([
      for gw in var.gateway_additional : !contains(["gateway-private", var.gateway_public_name], gw.name)
    ])
    error_message = "gateway_additional: names must be unique and different from gateway-private and gateway_public_name."
  }

  validation {
    condition     = alltrue([for gw in var.gateway_additional : contains(["internal", "external"], gw.load_balancer_type)])
    error_message = "gateway_additional: load_balancer_type must be \"internal\" or \"external\"."
  }

  validation {
    condition     = alltrue([for gw in var.gateway_additional : gw.autoscaling.min_replicas >= 1 && gw.autoscaling.min_replicas <= gw.autoscaling.max_replicas])
    error_message = "gateway_additional: autoscaling.min_replicas must be at least 1 and not above max_replicas."
  }

  validation {
    condition = length(var.gateway_additional) == 0 || var.nullplatform_base_helm_repository == null || (
      can(regex("^\\d+\\.\\d+\\.\\d+", var.nullplatform_base_helm_version)) &&
      try(
        tonumber(split(".", var.nullplatform_base_helm_version)[0]) > 2 ||
        (tonumber(split(".", var.nullplatform_base_helm_version)[0]) == 2 && tonumber(split(".", var.nullplatform_base_helm_version)[1]) >= 46),
        false
      )
    )
    error_message = "gateway_additional needs nullplatform_base_helm_version 2.46.0 or later; older base charts ignore it and create no extra gateways. A local chart (nullplatform_base_helm_repository = null) is not checked."
  }
}
############################################
# Control Plane
############################################

variable "control_plane_enabled" {
  type        = bool
  default     = null
  description = "Deprecated, ignored: the base chart no longer runs a control plane agent; the flag only created an unused Secret."
}

# Deprecated, no-op. The base chart stopped running a control plane agent
# sidecar (helm-charts ddf5332); the agent is installed by nullplatform/agent,
# whose image_tag is the one that matters. Kept, like control_plane_enabled and
# np_api_key, so existing callers keep planning; remove them from your
# configuration.
variable "control_plane_agent_image_repository" {
  type        = string
  description = "Deprecated, ignored: the base chart no longer runs a control plane agent. Configure the agent image in nullplatform/agent."
  default     = null
}

variable "control_plane_agent_image_tag" {
  type        = string
  description = "Deprecated, ignored: the base chart no longer runs a control plane agent. Configure the agent image in nullplatform/agent (image_tag)."
  default     = null
}

############################################
# Logging (global flag)
############################################

variable "logging_enabled" {
  type        = bool
  description = "Enable the logging layer."
  default     = true
}

variable "logging_application_logs_enabled" {
  type        = bool
  description = "Enable application log forwarding. Set to false to keep only http/sys metrics pipelines active across all providers."
  default     = true
}

variable "logging_mount_docker_containers" {
  type        = bool
  description = "Mount Docker container log paths. Enable when using Docker container runtime (e.g. Minikube)."
  default     = false
}

variable "logging_controller_image_repository" {
  type        = string
  description = "Container image repository for the logs controller DaemonSet."
  default     = "public.ecr.aws/nullplatform/k8s-logs-controller"
}

variable "logging_istio_access_logs_enabled" {
  type        = bool
  description = "Build HTTP logs and metrics from the Istio gateway access log for scopes without the nginx sidecar (TRAFFIC_PROXY=istio). Renders one Telemetry per gateway; istiod needs the np-gateway-access-log provider (infrastructure/commons/istio gateway_access_log_enabled)."
  default     = false
}

variable "logging_controller_image_tag" {
  # example: 1.6.0
  type        = string
  description = "No default: every install pins this deliberately — see VERSIONS.md. Container image tag for the logs controller DaemonSet."

  validation {
    condition     = var.logging_controller_image_tag != "" && !contains(["latest", "main", "master"], lower(var.logging_controller_image_tag))
    error_message = "logging_controller_image_tag must be a non-empty fixed version, not empty and not a moving reference."
  }
}

############################################
# Prometheus Exporter
############################################

variable "prometheus_enabled" {
  type        = bool
  description = "Enable the Prometheus exporter."
  default     = true
}

variable "exporter_prometheus_port" {
  type        = string
  description = "Port Number to Prometheus exporter."
  default     = "2021"
}

############################################
# GELF
############################################

variable "gelf_enabled" {
  type        = bool
  description = "Enable GELF output."
  default     = false
}

variable "gelf_host" {
  type        = string
  description = "GELF host."
  default     = ""
}

variable "gelf_port" {
  type        = number
  description = "GELF port."
  default     = 12201
}

############################################
# Loki
############################################

variable "loki_enabled" {
  type        = bool
  description = "Enable Loki output."
  default     = false
}

variable "loki_host" {
  type        = string
  description = "Loki host."
  default     = ""
}

variable "loki_port" {
  type        = number
  description = "Loki port."
  default     = 3100
}

variable "loki_user" {
  type        = string
  description = "Loki username (if applicable)."
  default     = ""
}

variable "loki_password" {
  type        = string
  description = "Loki password (if applicable)."
  sensitive   = true
  default     = ""
}

variable "loki_bearer_token" {
  type        = string
  description = "Loki bearer token (if applicable)."
  sensitive   = true
  default     = ""
}

############################################
# Dynatrace
############################################

variable "dynatrace_enabled" {
  type        = bool
  description = "Enable Dynatrace integration."
  default     = false
}

variable "dynatrace_logs_enabled" {
  type        = bool
  description = "Enable log forwarding to Dynatrace. Set to false to send only metrics."
  default     = true
}

variable "dynatrace_metrics_enabled" {
  type        = bool
  description = "Enable metrics forwarding to Dynatrace. Set to false to send only logs."
  default     = true
}

variable "dynatrace_api_key" {
  type        = string
  description = "Dynatrace API key."
  sensitive   = true
  default     = ""
}

variable "dynatrace_environment_id" {
  type        = string
  description = "Dynatrace environment ID."
  default     = ""
}

############################################
# Datadog
############################################

variable "datadog_enabled" {
  type        = bool
  description = "Enable Datadog integration."
  default     = false
}

variable "datadog_logs_enabled" {
  type        = bool
  description = "Enable log forwarding to Datadog. Set to false to send only metrics."
  default     = true
}

variable "datadog_metrics_enabled" {
  type        = bool
  description = "Enable metrics forwarding to Datadog. Set to false to send only logs."
  default     = true
}

variable "datadog_api_key" {
  type        = string
  description = "Datadog API key."
  sensitive   = true
  default     = ""
}

variable "datadog_region" {
  type        = string
  description = "Datadog region (e.g., us, eu)."
  default     = ""
}

############################################
# New Relic
############################################

variable "newrelic_enabled" {
  type        = bool
  description = "Enable New Relic integration."
  default     = false
}

variable "newrelic_logs_enabled" {
  type        = bool
  description = "Enable log forwarding to New Relic. Set to false to send only metrics."
  default     = true
}

variable "newrelic_metrics_enabled" {
  type        = bool
  description = "Enable metrics forwarding to New Relic. Set to false to send only logs."
  default     = true
}

variable "newrelic_license_key" {
  type        = string
  description = "New Relic license key."
  sensitive   = true
  default     = ""
}

variable "newrelic_region" {
  type        = string
  description = "New Relic region (e.g., US, EU)."
  default     = ""
}

############################################
# CloudWatch
############################################

variable "cloudwatch_enabled" {
  type        = bool
  description = "Enable CloudWatch (global switch)."
  default     = false
}

variable "cloudwatch_logs_enabled" {
  type        = bool
  description = "Enable log forwarding to CloudWatch."
  default     = false
}

variable "cloudwatch_performance_metrics_enabled" {
  type        = bool
  description = "Enable performance metrics in CloudWatch."
  default     = false
}

variable "cloudwatch_custom_metrics_enabled" {
  type        = bool
  description = "Enable custom metrics in CloudWatch."
  default     = false
}

variable "cloudwatch_access_logs_enabled" {
  type        = bool
  description = "Enable access logs in CloudWatch."
  default     = false
}

variable "cloudwatch_service_account_annotations" {
  type        = map(string)
  description = "Annotations for the logs controller ServiceAccount (nullplatform-pod-metadata-reader-sa). Rendered only when cloudwatch_enabled is true. Set eks.amazonaws.com/role-arn here to use IRSA instead of the node instance role."
  default     = {}
}

############################################
# Metrics Server
############################################

variable "metrics_server_enabled" {
  type        = bool
  description = "Enable the metrics server."
  default     = false
}

############################################
# Gateway API / Gateways
############################################

variable "gateways_enabled" {
  type        = bool
  description = "Enable gateway resources (Helm chart)."
  default     = true
}

variable "gateway_api_enabled" {
  type        = bool
  description = "Enable the Gateway API."
  default     = false
}

variable "gateway_api_crds_install" {
  type        = bool
  description = "Install Gateway API CRDs."
  default     = false
}


variable "gateway_public_aws_name" {
  type        = string
  description = "Name of public gateway in AWS."
  default     = "k8s-nullplatform-internet-facing"
}

variable "gateway_internal_aws_name" {
  type        = string
  description = "Name of private gateway in AWS."
  default     = "k8s-nullplatform-internal"
}

############################################
# Gateway Security Resource IDs
# These are outputs from the security submodules:
#   infrastructure/aws/security
#   infrastructure/azure/security
#   infrastructure/gcp/security
############################################

variable "gateway_public_aws_security_group_id" {
  type        = string
  description = "The ID of the AWS security group for the public gateway. Output from infrastructure/aws/security module."
  default     = ""
}

variable "gateway_private_aws_security_group_id" {
  type        = string
  description = "The ID of the AWS security group for the private gateway. Output from infrastructure/aws/security module."
  default     = ""
}

variable "gateway_public_azure_nsg_id" {
  type        = string
  description = "The ID of the Azure NSG for the public gateway. Output from infrastructure/azure/security module."
  default     = ""
}

variable "gateway_private_azure_nsg_id" {
  type        = string
  description = "The ID of the Azure NSG for the private gateway. Output from infrastructure/azure/security module."
  default     = ""
}

variable "gateway_public_gcp_firewall_name" {
  type        = string
  description = "The name of the GCP firewall rule for the public gateway. Output from infrastructure/gcp/security module."
  default     = ""
}

variable "gateway_private_gcp_firewall_name" {
  type        = string
  description = "The name of the GCP firewall rule for the private gateway. Output from infrastructure/gcp/security module."
  default     = ""
}

# OCI Gateway Security
variable "gateway_public_oci_security_list_management_mode" {
  type        = string
  description = "OCI Load Balancer security list management mode for the public gateway. Options: 'All' (recommended - auto-manages security lists), 'Frontend' (only frontend rules), 'None' (manual management)."
  default     = "All"
}

variable "gateway_private_oci_security_list_management_mode" {
  type        = string
  description = "OCI Load Balancer security list management mode for the private gateway. Options: 'All' (recommended - auto-manages security lists), 'Frontend' (only frontend rules), 'None' (manual management)."
  default     = "All"
}

variable "gateway_public_oci_subnet" {
  type        = string
  description = "OCI subnet OCID for the public gateway load balancer (sets service.beta.kubernetes.io/oci-load-balancer-subnet1)."
  default     = ""
}

variable "gateway_private_oci_subnet" {
  type        = string
  description = "OCI subnet OCID for the private gateway load balancer (sets service.beta.kubernetes.io/oci-load-balancer-subnet1)."
  default     = ""
}

############################################
# Image Pull Secrets
############################################

variable "image_pull_secrets_enabled" {
  type        = bool
  description = "Create and use an image pull secret."
  default     = false
}

variable "image_pull_secrets_registry" {
  type        = string
  description = "Registry URL for the image pull secret."
  default     = ""
}

variable "image_pull_secrets_username" {
  type        = string
  description = "Registry username."
  default     = ""
}

variable "image_pull_secrets_password" {
  type        = string
  description = "Registry password or token."
  sensitive   = true
  default     = ""
}

############################################
# Ingress Controller
############################################
# ============================================================
# IngressControllers configuration
# ============================================================

variable "ingressControllers" {
  description = "Configuración de los IngressControllers públicos y privados"
  type = object({
    public = object({
      name    = string
      enabled = bool
      scope   = string
      domain  = string
    })
    private = object({
      name    = string
      enabled = bool
      scope   = string
      domain  = string
    })
  })

  default = {
    public = {
      name    = "internet-facing"
      enabled = false
      scope   = "External"
      domain  = ""
    }
    private = {
      name    = "internal"
      enabled = false
      scope   = "Internal"
      domain  = ""
    }
  }
}

# Surfaces the deprecation at plan time (a check failure is a warning, never an
# error) instead of silently ignoring values callers still pass.
check "control_plane_agent_inputs_deprecated" {
  assert {
    condition     = var.control_plane_agent_image_tag == null && var.control_plane_agent_image_repository == null && var.control_plane_enabled == null && var.np_api_key == null
    error_message = "control_plane_enabled, control_plane_agent_image_tag, control_plane_agent_image_repository and np_api_key are deprecated and ignored: the base chart no longer runs a control plane agent nor needs an API key. Remove them; the agent image and key live in nullplatform/agent (image_tag, api_key)."
  }
}

# Older charts ignore gateway.inCluster.ports: warn instead of failing the plan.
check "gateway_in_cluster_ports_need_chart_2_47" {
  assert {
    condition = var.gateway_in_cluster_ports == tolist([8080]) || var.nullplatform_base_helm_repository == null || (
      can(regex("^\\d+\\.\\d+\\.\\d+", var.nullplatform_base_helm_version)) &&
      try(
        tonumber(split(".", var.nullplatform_base_helm_version)[0]) > 2 ||
        (tonumber(split(".", var.nullplatform_base_helm_version)[0]) == 2 && tonumber(split(".", var.nullplatform_base_helm_version)[1]) >= 47),
        false
      )
    )
    error_message = "gateway_in_cluster_ports needs nullplatform_base_helm_version 2.47.0 or later; older base charts ignore it and create no in-cluster listeners."
  }
}
