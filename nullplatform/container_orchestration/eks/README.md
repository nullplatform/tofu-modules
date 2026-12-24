# Module: eks

## Description

Configures a Nullplatform EKS provider configuration resource that registers an Amazon EKS cluster with the Nullplatform platform, defining traffic routing, naming, resource management, and security settings for scope deployments

## Architecture

The module constructs a set of nested locals that merge optional variables into structured attribute maps (cluster, balancer, gateway, network, resource_management, security, traffic_manager, naming), then encodes them as JSON and passes them to a single nullplatform_provider_config resource of type 'eks-configuration'. Input variables are conditionally included in each attribute group only when non-empty or non-null, preventing drift from API-injected defaults. The nullplatform_provider_config resource binds the configuration to a specific NRN and optional dimensions, enabling multi-environment or multi-cluster targeting.

## Features

- Creates a nullplatform_provider_config resource that registers EKS cluster identity and default application namespace with the Nullplatform platform
- Configures ALB traffic routing with support for public and private load balancers, capacity thresholds, autocreation settings, and additional balancer pools to bypass the 100-rule limit
- Configures Istio gateway routing with public, private, and additional gateways as alternatives to ALB-based traffic management
- Pins the traffic manager sidecar container to a specific immutable version tag and configurable pod port to prevent silent image drift on pod restarts
- Supports nginx or Istio as the HTTP metrics source via the traffic_proxy setting, applied on each scope's next deployment
- Controls Kubernetes object naming strategy across ids, qualified, and custom modes with configurable deployment and scope name patterns
- Applies dynamic Kubernetes object modifiers and security settings including image pull secrets and a custom service account name

## Basic Usage

```hcl
module "eks" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/eks?ref=v9.33.0"

  cluster_name            = "your-cluster-name"
  nrn                     = "your-nrn"
  traffic_manager_version = "your-traffic-manager-version"
}
```

### Usage with Traffic Manager Version - Latest Tag

```hcl
module "eks" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/eks?ref=v9.33.0"

  cluster_name            = "your-cluster-name"
  nrn                     = "your-nrn"
  traffic_manager_version = "latest"
}
```

### Usage with Traffic Manager Version - Main Tag

```hcl
module "eks" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/eks?ref=v9.33.0"

  cluster_name            = "your-cluster-name"
  nrn                     = "your-nrn"
  traffic_manager_version = "main"
}
```

### Usage with Traffic Manager Version - Master Tag

```hcl
module "eks" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/eks?ref=v9.33.0"

  cluster_name            = "your-cluster-name"
  nrn                     = "your-nrn"
  traffic_manager_version = "master"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.eks.id
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | ~> 0.0.86 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_nullplatform"></a> [nullplatform](#provider\_nullplatform) | 0.0.95 |

## Resources

| Name | Type |
|------|------|
| [nullplatform_provider_config.eks_config](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/provider_config) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_additional_private_balancer_names"></a> [additional\_private\_balancer\_names](#input\_additional\_private\_balancer\_names) | Additional private load balancers to support scope deployments beyond the 100-rule ALB limit | `list(string)` | `[]` | no |
| <a name="input_additional_private_gateways"></a> [additional\_private\_gateways](#input\_additional\_private\_gateways) | Extra gateways the HTTPRoute of private scopes is also attached to, besides the private gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster | <pre>list(object({<br/>    name      = string<br/>    namespace = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_additional_public_balancer_names"></a> [additional\_public\_balancer\_names](#input\_additional\_public\_balancer\_names) | Additional public-facing load balancers to support scope deployments beyond the 100-rule ALB limit | `list(string)` | `[]` | no |
| <a name="input_additional_public_gateways"></a> [additional\_public\_gateways](#input\_additional\_public\_gateways) | Extra gateways the HTTPRoute of public scopes is also attached to, besides the public gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster | <pre>list(object({<br/>    name      = string<br/>    namespace = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_alb_autocreate_enabled"></a> [alb\_autocreate\_enabled](#input\_alb\_autocreate\_enabled) | Let scope creation provision a new ALB when every ALB in the pool is at alb\_capacity\_threshold, and register it in this provider's additional public or private balancer names. Requires DNS\_TYPE route53. Null keeps the scope's default (disabled) | `bool` | `null` | no |
| <a name="input_alb_autocreate_name_prefix"></a> [alb\_autocreate\_name\_prefix](#input\_alb\_autocreate\_name\_prefix) | Prefix of autocreated ALB names, which end as <prefix><public\|private>-<6 hex>. Empty keeps the scope's default (nullplatform-auto-) | `string` | `""` | no |
| <a name="input_alb_autocreate_timeout_seconds"></a> [alb\_autocreate\_timeout\_seconds](#input\_alb\_autocreate\_timeout\_seconds) | Seconds scope creation waits for an autocreated ALB to become active before failing. Null keeps the scope's default (300) | `number` | `null` | no |
| <a name="input_alb_capacity_threshold"></a> [alb\_capacity\_threshold](#input\_alb\_capacity\_threshold) | Maximum ALB rule usage percentage (50-99). The remaining capacity reserves slots for concurrent deployments. Higher values maximize ALB utilization but increase the risk of hitting the rule limit | `number` | `null` | no |
| <a name="input_balancer_group_suffix"></a> [balancer\_group\_suffix](#input\_balancer\_group\_suffix) | Suffix added to the ALB name, enabling management across multiple clusters in the same account | `string` | `""` | no |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | The name of the Amazon EKS cluster | `string` | n/a | yes |
| <a name="input_dimensions"></a> [dimensions](#input\_dimensions) | Dimensions for the provider configuration | `map(any)` | `{}` | no |
| <a name="input_gateway_namespace"></a> [gateway\_namespace](#input\_gateway\_namespace) | Kubernetes namespace where the gateways are deployed. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateways' when unset | `string` | `""` | no |
| <a name="input_image_pull_secrets"></a> [image\_pull\_secrets](#input\_image\_pull\_secrets) | List of secret names to use image pull secrets for secure access to private container images | `list(string)` | `[]` | no |
| <a name="input_max_cores_multiplier"></a> [max\_cores\_multiplier](#input\_max\_cores\_multiplier) | Sets the ratio between requested and limit CPU. Default value is 3, must be a number greater than or equal to 1 | `string` | `""` | no |
| <a name="input_max_milicores"></a> [max\_milicores](#input\_max\_milicores) | Sets the maximum amount of CPU mili cores a pod can use | `string` | `""` | no |
| <a name="input_memory_cpu_ratio"></a> [memory\_cpu\_ratio](#input\_memory\_cpu\_ratio) | Amount of MiB of ram per CPU. Default value is 2048, it means 1 core for every 2 GiB of RAM | `string` | `""` | no |
| <a name="input_memory_request_to_limit_ratio"></a> [memory\_request\_to\_limit\_ratio](#input\_memory\_request\_to\_limit\_ratio) | Sets the ratio between requested and limit memory. Default value is 1, must be a number greater than or equal to 1 | `string` | `""` | no |
| <a name="input_namespace_application_default"></a> [namespace\_application\_default](#input\_namespace\_application\_default) | Default Kubernetes namespace for applications. Accepts a pattern the k8s scope renders per scope, e.g. {.namespace.slug} for one Kubernetes namespace per nullplatform namespace | `string` | `"nullplatform"` | no |
| <a name="input_naming_deployment_pattern"></a> [naming\_deployment\_pattern](#input\_naming\_deployment\_pattern) | Name pattern for the objects a deployment creates (Deployment, Service, HPA, Secret, PodDisruptionBudget), e.g. {.application.slug}-{.scope.slug}-{.deployment.id}. Read only when naming\_strategy is 'custom' | `string` | `"{.application.slug}-{.scope.slug}-{.deployment.id}"` | no |
| <a name="input_naming_scope_pattern"></a> [naming\_scope\_pattern](#input\_naming\_scope\_pattern) | Name pattern for the objects that outlive a deployment (Ingress, HTTPRoute, serving certificate), e.g. {.application.slug}-{.scope.slug}-{.scope.id}. Read only when naming\_strategy is 'custom'. Only applies to scopes created after the change | `string` | `"{.application.slug}-{.scope.slug}-{.scope.id}"` | no |
| <a name="input_naming_strategy"></a> [naming\_strategy](#input\_naming\_strategy) | How Kubernetes object names are built: 'ids' (e.g. d-123456-789012), 'qualified' (application and scope slugs) or 'custom' (the naming patterns). Existing objects are never renamed. Defaults to 'qualified' | `string` | `"qualified"` | no |
| <a name="input_nrn"></a> [nrn](#input\_nrn) | Nullplatform NRN (e.g., organization=X:account=Y:namespace=Z) | `string` | n/a | yes |
| <a name="input_object_modifiers"></a> [object\_modifiers](#input\_object\_modifiers) | List of modifications to dynamically modify k8s objects | <pre>list(object({<br/>    selector = string<br/>    action   = string<br/>    type     = string<br/>    value    = optional(string, "")<br/>  }))</pre> | `[]` | no |
| <a name="input_private_balancer_name"></a> [private\_balancer\_name](#input\_private\_balancer\_name) | The name of the private load balancer for internal traffic routing | `string` | `""` | no |
| <a name="input_private_gateway_name"></a> [private\_gateway\_name](#input\_private\_gateway\_name) | Name of the private gateway. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateway-internal' when unset | `string` | `""` | no |
| <a name="input_public_balancer_name"></a> [public\_balancer\_name](#input\_public\_balancer\_name) | The name of the public-facing load balancer for external traffic routing | `string` | `""` | no |
| <a name="input_public_gateway_name"></a> [public\_gateway\_name](#input\_public\_gateway\_name) | Name of the public gateway. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateway-public' when unset | `string` | `""` | no |
| <a name="input_service_account_name"></a> [service\_account\_name](#input\_service\_account\_name) | The name of the Kubernetes service account used for deployments | `string` | `""` | no |
| <a name="input_service_to_service_enabled"></a> [service\_to\_service\_enabled](#input\_service\_to\_service\_enabled) | Enable communication through cluster-local URLs. Each scope gets a URL like http://my-app-my-scope.nullplatform.svc.cluster.local:8080 that other apps in the same cluster can call without leaving it. Off by default | `bool` | `null` | no |
| <a name="input_traffic_manager_port"></a> [traffic\_manager\_port](#input\_traffic\_manager\_port) | Port the traffic manager sidecar binds inside the pod. Defaults to 80 when unset. Set a different port (10080 recommended) when the cluster does not allow pod-to-pod traffic on port 80, which surfaces as a healthy pod that receives no traffic because kubelet probes are node-local and bypass the filtering. Open the port for pod-to-pod traffic before setting this value | `number` | `80` | no |
| <a name="input_traffic_manager_version"></a> [traffic\_manager\_version](#input\_traffic\_manager\_version) | No default: every install pins this deliberately — see VERSIONS.md. Pinned rather than tracking latest: a moving tag means a pod restart can pull a different build with no apply in between. Tag for the traffic manager sidecar container | `string` | n/a | yes |
| <a name="input_traffic_proxy"></a> [traffic\_proxy](#input\_traffic\_proxy) | Source of the scopes' HTTP metrics: 'nginx' (traffic manager sidecar) or 'istio' (no sidecar, needs the gateway access logs on and a scopes version later than 1.23.1). Applies on each scope's next deployment. Null leaves it unset, so the agent's TRAFFIC\_PROXY applies | `string` | `null` | no |
| <a name="input_use_nullplatform_namespace"></a> [use\_nullplatform\_namespace](#input\_use\_nullplatform\_namespace) | When enabled, uses the nullplatform system namespace instead of a custom namespace | `bool` | `false` | no |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "eks",
  "description": "Configures a Nullplatform EKS provider configuration resource that registers an Amazon EKS cluster with the Nullplatform platform, defining traffic routing, naming, resource management, and security settings for scope deployments",
  "architecture": "The module constructs a set of nested locals that merge optional variables into structured attribute maps (cluster, balancer, gateway, network, resource_management, security, traffic_manager, naming), then encodes them as JSON and passes them to a single nullplatform_provider_config resource of type 'eks-configuration'. Input variables are conditionally included in each attribute group only when non-empty or non-null, preventing drift from API-injected defaults. The nullplatform_provider_config resource binds the configuration to a specific NRN and optional dimensions, enabling multi-environment or multi-cluster targeting.",
  "features": [
    "Creates a nullplatform_provider_config resource that registers EKS cluster identity and default application namespace with the Nullplatform platform",
    "Configures ALB traffic routing with support for public and private load balancers, capacity thresholds, autocreation settings, and additional balancer pools to bypass the 100-rule limit",
    "Configures Istio gateway routing with public, private, and additional gateways as alternatives to ALB-based traffic management",
    "Pins the traffic manager sidecar container to a specific immutable version tag and configurable pod port to prevent silent image drift on pod restarts",
    "Supports nginx or Istio as the HTTP metrics source via the traffic_proxy setting, applied on each scope's next deployment",
    "Controls Kubernetes object naming strategy across ids, qualified, and custom modes with configurable deployment and scope name patterns",
    "Applies dynamic Kubernetes object modifiers and security settings including image pull secrets and a custom service account name"
  ],
  "inputs": [
    {
      "name": "nrn",
      "description": "Nullplatform NRN (e.g., organization=X:account=Y:namespace=Z)",
      "required": true
    },
    {
      "name": "cluster_name",
      "description": "The name of the Amazon EKS cluster",
      "required": true
    },
    {
      "name": "traffic_manager_version",
      "description": "No default: every install pins this deliberately — see VERSIONS.md. Pinned rather than tracking latest: a moving tag means a pod restart can pull a different build with no apply in between. Tag for the traffic manager sidecar container",
      "required": true
    },
    {
      "name": "additional_public_balancer_names",
      "description": "Additional public-facing load balancers to support scope deployments beyond the 100-rule ALB limit",
      "required": false
    },
    {
      "name": "additional_private_balancer_names",
      "description": "Additional private load balancers to support scope deployments beyond the 100-rule ALB limit",
      "required": false
    },
    {
      "name": "alb_capacity_threshold",
      "description": "Maximum ALB rule usage percentage (50-99). The remaining capacity reserves slots for concurrent deployments. Higher values maximize ALB utilization but increase the risk of hitting the rule limit",
      "required": false
    },
    {
      "name": "alb_autocreate_name_prefix",
      "description": "Prefix of autocreated ALB names, which end as <prefix><public|private>-<6 hex>. Empty keeps the scope's default (nullplatform-auto-)",
      "required": false
    },
    {
      "name": "alb_autocreate_timeout_seconds",
      "description": "Seconds scope creation waits for an autocreated ALB to become active before failing. Null keeps the scope's default (300)",
      "required": false
    },
    {
      "name": "gateway_namespace",
      "description": "Kubernetes namespace where the gateways are deployed. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateways' when unset",
      "required": false
    },
    {
      "name": "public_gateway_name",
      "description": "Name of the public gateway. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateway-public' when unset",
      "required": false
    },
    {
      "name": "private_gateway_name",
      "description": "Name of the private gateway. Only used when scopes route through Istio gateways instead of an ALB. Defaults to 'gateway-internal' when unset",
      "required": false
    },
    {
      "name": "additional_public_gateways",
      "description": "Extra gateways the HTTPRoute of public scopes is also attached to, besides the public gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster",
      "required": false
    },
    {
      "name": "additional_private_gateways",
      "description": "Extra gateways the HTTPRoute of private scopes is also attached to, besides the private gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster",
      "required": false
    },
    {
      "name": "service_to_service_enabled",
      "description": "Enable communication through cluster-local URLs. Each scope gets a URL like http://my-app-my-scope.nullplatform.svc.cluster.local:8080 that other apps in the same cluster can call without leaving it. Off by default",
      "required": false
    },
    {
      "name": "traffic_manager_port",
      "description": "Port the traffic manager sidecar binds inside the pod. Defaults to 80 when unset. Set a different port (10080 recommended) when the cluster does not allow pod-to-pod traffic on port 80, which surfaces as a healthy pod that receives no traffic because kubelet probes are node-local and bypass the filtering. Open the port for pod-to-pod traffic before setting this value",
      "required": false
    },
    {
      "name": "traffic_proxy",
      "description": "Source of the scopes' HTTP metrics: 'nginx' (traffic manager sidecar) or 'istio' (no sidecar, needs the gateway access logs on and a scopes version later than 1.23.1). Applies on each scope's next deployment. Null leaves it unset, so the agent's TRAFFIC_PROXY applies",
      "required": false
    },
    {
      "name": "naming_strategy",
      "description": "How Kubernetes object names are built: 'ids' (e.g. d-123456-789012), 'qualified' (application and scope slugs) or 'custom' (the naming patterns). Existing objects are never renamed. Defaults to 'qualified'",
      "required": false
    },
    {
      "name": "naming_deployment_pattern",
      "description": "Name pattern for the objects a deployment creates (Deployment, Service, HPA, Secret, PodDisruptionBudget), e.g. {.application.slug}-{.scope.slug}-{.deployment.id}. Read only when naming_strategy is 'custom'",
      "required": false
    },
    {
      "name": "naming_scope_pattern",
      "description": "Name pattern for the objects that outlive a deployment (Ingress, HTTPRoute, serving certificate), e.g. {.application.slug}-{.scope.slug}-{.scope.id}. Read only when naming_strategy is 'custom'. Only applies to scopes created after the change",
      "required": false
    },
    {
      "name": "dimensions",
      "description": "Dimensions for the provider configuration",
      "required": false
    },
    {
      "name": "namespace_application_default",
      "description": "Default Kubernetes namespace for applications. Accepts a pattern the k8s scope renders per scope, e.g. {.namespace.slug} for one Kubernetes namespace per nullplatform namespace",
      "required": false
    },
    {
      "name": "use_nullplatform_namespace",
      "description": "When enabled, uses the nullplatform system namespace instead of a custom namespace",
      "required": false
    },
    {
      "name": "public_balancer_name",
      "description": "The name of the public-facing load balancer for external traffic routing",
      "required": false
    },
    {
      "name": "private_balancer_name",
      "description": "The name of the private load balancer for internal traffic routing",
      "required": false
    },
    {
      "name": "alb_autocreate_enabled",
      "description": "Let scope creation provision a new ALB when every ALB in the pool is at alb_capacity_threshold, and register it in this provider's additional public or private balancer names. Requires DNS_TYPE route53. Null keeps the scope's default (disabled)",
      "required": false
    },
    {
      "name": "balancer_group_suffix",
      "description": "Suffix added to the ALB name, enabling management across multiple clusters in the same account",
      "required": false
    },
    {
      "name": "memory_cpu_ratio",
      "description": "Amount of MiB of ram per CPU. Default value is 2048, it means 1 core for every 2 GiB of RAM",
      "required": false
    },
    {
      "name": "memory_request_to_limit_ratio",
      "description": "Sets the ratio between requested and limit memory. Default value is 1, must be a number greater than or equal to 1",
      "required": false
    },
    {
      "name": "max_cores_multiplier",
      "description": "Sets the ratio between requested and limit CPU. Default value is 3, must be a number greater than or equal to 1",
      "required": false
    },
    {
      "name": "max_milicores",
      "description": "Sets the maximum amount of CPU mili cores a pod can use",
      "required": false
    },
    {
      "name": "image_pull_secrets",
      "description": "List of secret names to use image pull secrets for secure access to private container images",
      "required": false
    },
    {
      "name": "service_account_name",
      "description": "The name of the Kubernetes service account used for deployments",
      "required": false
    },
    {
      "name": "object_modifiers",
      "description": "List of modifications to dynamically modify k8s objects",
      "required": false
    }
  ],
  "outputs": [],
  "hash": "be4047a3c659c40d1cad08ddb4e5e435"
}
END_AI_METADATA -->
