# Module: gke

## Description

Configures a GKE cluster provider configuration in Nullplatform by creating a nullplatform_provider_config resource with gateway, traffic manager, resource management, security, and naming settings

## Architecture

The module constructs a structured attributes map from input variables using locals, merging gateway configuration (public/private names, namespace, additional gateways), traffic manager settings, resource management ratios, security options, and naming strategy into a single JSON-encoded payload. A single nullplatform_provider_config resource of type 'gke-configuration' is created, binding the NRN identifier to the encoded attributes and optional dimensions. Input variables flow through locals that filter empty/null values before encoding, ensuring only explicitly set options are included in the provider configuration payload.

## Features

- Creates a nullplatform_provider_config resource of type gke-configuration binding a GKE cluster to Nullplatform
- Configures public and private Kubernetes Gateway API gateway references with optional namespace override
- Supports additional public and private gateways for multi-gateway HTTPRoute attachment
- Configures traffic manager sidecar version pinning with nginx or istio proxy source selection
- Sets Kubernetes resource management ratios including memory/CPU ratio, request-to-limit ratios, and max milicores
- Applies flexible Kubernetes object naming strategies (ids, qualified, or custom patterns) for deployments and scopes
- Supports dynamic Kubernetes object modifiers and optional image pull secrets with service account configuration

## Basic Usage

```hcl
module "gke" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/gke?ref=v9.34.0"

  cluster_name            = "your-cluster-name"
  location                = "your-location"
  nrn                     = "your-nrn"
  public_gateway_name     = "your-public-gateway-name"
  traffic_manager_version = "your-traffic-manager-version"
}
```

### Usage with Public Gateway (DNS Subdomain Name)

```hcl
module "gke" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/gke?ref=v9.34.0"

  cluster_name            = "your-cluster-name"
  location                = "your-location"
  nrn                     = "your-nrn"
  public_gateway_name     = "^[a-z0-9]([-a-z0-9.]{0,251}[a-z0-9])?$"
  traffic_manager_version = "your-traffic-manager-version"
}
```

### Usage with Traffic Manager Fixed Version

```hcl
module "gke" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/gke?ref=v9.34.0"

  cluster_name            = "your-cluster-name"
  location                = "your-location"
  nrn                     = "your-nrn"
  public_gateway_name     = "your-public-gateway-name"
  traffic_manager_version = "latest"
}
```

### Usage with Traffic Manager Fixed Version

```hcl
module "gke" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/gke?ref=v9.34.0"

  cluster_name            = "your-cluster-name"
  location                = "your-location"
  nrn                     = "your-nrn"
  public_gateway_name     = "your-public-gateway-name"
  traffic_manager_version = "main"
}
```

### Usage with Traffic Manager Fixed Version

```hcl
module "gke" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/container_orchestration/gke?ref=v9.34.0"

  cluster_name            = "your-cluster-name"
  location                = "your-location"
  nrn                     = "your-nrn"
  public_gateway_name     = "your-public-gateway-name"
  traffic_manager_version = "master"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.gke.id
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
| [nullplatform_provider_config.gke_config](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/provider_config) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_additional_private_gateways"></a> [additional\_private\_gateways](#input\_additional\_private\_gateways) | Extra gateways the HTTPRoute of private scopes is also attached to, besides the private gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster | <pre>list(object({<br/>    name      = string<br/>    namespace = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_additional_public_gateways"></a> [additional\_public\_gateways](#input\_additional\_public\_gateways) | Extra gateways the HTTPRoute of public scopes is also attached to, besides the public gateway. namespace defaults to the gateway namespace. Every gateway must exist in the cluster | <pre>list(object({<br/>    name      = string<br/>    namespace = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | The name of the GKE cluster | `string` | n/a | yes |
| <a name="input_dimensions"></a> [dimensions](#input\_dimensions) | Dimensions for the provider configuration | `map(any)` | `{}` | no |
| <a name="input_gateway_namespace"></a> [gateway\_namespace](#input\_gateway\_namespace) | Kubernetes namespace where the gateway is deployed | `string` | `"istio-ingress-system"` | no |
| <a name="input_image_pull_secrets"></a> [image\_pull\_secrets](#input\_image\_pull\_secrets) | List of secret names to use image pull secrets for secure access to private container images | `list(string)` | `[]` | no |
| <a name="input_location"></a> [location](#input\_location) | The location where the GKE cluster is deployed (zone or region, e.g., 'us-central1-a', 'us-west1') | `string` | n/a | yes |
| <a name="input_max_cores_multiplier"></a> [max\_cores\_multiplier](#input\_max\_cores\_multiplier) | Sets the ratio between requested and limit CPU. Default value is 3, must be a number greater than or equal to 1 | `string` | `""` | no |
| <a name="input_max_milicores"></a> [max\_milicores](#input\_max\_milicores) | Sets the maximum amount of CPU mili cores a pod can use | `string` | `""` | no |
| <a name="input_memory_cpu_ratio"></a> [memory\_cpu\_ratio](#input\_memory\_cpu\_ratio) | Amount of MiB of ram per CPU. Default value is 2048, it means 1 core for every 2 GiB of RAM | `string` | `""` | no |
| <a name="input_memory_request_to_limit_ratio"></a> [memory\_request\_to\_limit\_ratio](#input\_memory\_request\_to\_limit\_ratio) | Sets the ratio between requested and limit memory. Default value is 1, must be a number greater than or equal to 1 | `string` | `""` | no |
| <a name="input_namespace_application_default"></a> [namespace\_application\_default](#input\_namespace\_application\_default) | Default Kubernetes namespace for applications. Accepts a pattern the k8s scope renders per scope, e.g. {.namespace.slug} for one Kubernetes namespace per nullplatform namespace | `string` | `"nullplatform"` | no |
| <a name="input_naming_deployment_pattern"></a> [naming\_deployment\_pattern](#input\_naming\_deployment\_pattern) | Name pattern for the objects a deployment creates (Deployment, Service, HPA, Secret, PodDisruptionBudget), e.g. {.application.slug}-{.scope.slug}-{.deployment.id}. Read only when naming\_strategy is 'custom' | `string` | `""` | no |
| <a name="input_naming_scope_pattern"></a> [naming\_scope\_pattern](#input\_naming\_scope\_pattern) | Name pattern for the objects that outlive a deployment (Ingress, HTTPRoute, serving certificate), e.g. {.application.slug}-{.scope.slug}-{.scope.id}. Read only when naming\_strategy is 'custom'. Only applies to scopes created after the change | `string` | `""` | no |
| <a name="input_naming_strategy"></a> [naming\_strategy](#input\_naming\_strategy) | How Kubernetes object names are built: 'ids' (e.g. d-123456-789012), 'qualified' (application and scope slugs) or 'custom' (the naming patterns). Existing objects are never renamed. Defaults to 'qualified' | `string` | `"qualified"` | no |
| <a name="input_nrn"></a> [nrn](#input\_nrn) | Nullplatform NRN (e.g., organization=X:account=Y:namespace=Z) | `string` | n/a | yes |
| <a name="input_object_modifiers"></a> [object\_modifiers](#input\_object\_modifiers) | List of modifications to dynamically modify k8s objects | <pre>list(object({<br/>    selector = string<br/>    action   = string<br/>    type     = string<br/>    value    = optional(string, "")<br/>  }))</pre> | `[]` | no |
| <a name="input_private_gateway_name"></a> [private\_gateway\_name](#input\_private\_gateway\_name) | Name of the private gateway | `string` | `""` | no |
| <a name="input_public_gateway_name"></a> [public\_gateway\_name](#input\_public\_gateway\_name) | Name of the public gateway | `string` | n/a | yes |
| <a name="input_service_account_name"></a> [service\_account\_name](#input\_service\_account\_name) | The name of the Kubernetes service account used for deployments | `string` | `""` | no |
| <a name="input_service_to_service_enabled"></a> [service\_to\_service\_enabled](#input\_service\_to\_service\_enabled) | Enable communication through cluster-local URLs. Each scope gets a URL like http://my-app-my-scope.nullplatform.svc.cluster.local:8080 that other apps in the same cluster can call without leaving it. Off by default | `bool` | `null` | no |
| <a name="input_traffic_manager_version"></a> [traffic\_manager\_version](#input\_traffic\_manager\_version) | No default: every install pins this deliberately — see VERSIONS.md. Tag for the traffic manager sidecar container | `string` | n/a | yes |
| <a name="input_traffic_proxy"></a> [traffic\_proxy](#input\_traffic\_proxy) | Source of the scopes' HTTP metrics: 'nginx' (traffic manager sidecar) or 'istio' (no sidecar, needs the gateway access logs on and a scopes version later than 1.23.1). Applies on each scope's next deployment. Null leaves it unset, so the agent's TRAFFIC\_PROXY applies | `string` | `null` | no |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "gke",
  "description": "Configures a GKE cluster provider configuration in Nullplatform by creating a nullplatform_provider_config resource with gateway, traffic manager, resource management, security, and naming settings",
  "architecture": "The module constructs a structured attributes map from input variables using locals, merging gateway configuration (public/private names, namespace, additional gateways), traffic manager settings, resource management ratios, security options, and naming strategy into a single JSON-encoded payload. A single nullplatform_provider_config resource of type 'gke-configuration' is created, binding the NRN identifier to the encoded attributes and optional dimensions. Input variables flow through locals that filter empty/null values before encoding, ensuring only explicitly set options are included in the provider configuration payload.",
  "features": [
    "Creates a nullplatform_provider_config resource of type gke-configuration binding a GKE cluster to Nullplatform",
    "Configures public and private Kubernetes Gateway API gateway references with optional namespace override",
    "Supports additional public and private gateways for multi-gateway HTTPRoute attachment",
    "Configures traffic manager sidecar version pinning with nginx or istio proxy source selection",
    "Sets Kubernetes resource management ratios including memory/CPU ratio, request-to-limit ratios, and max milicores",
    "Applies flexible Kubernetes object naming strategies (ids, qualified, or custom patterns) for deployments and scopes",
    "Supports dynamic Kubernetes object modifiers and optional image pull secrets with service account configuration"
  ],
  "inputs": [
    {
      "name": "nrn",
      "description": "Nullplatform NRN (e.g., organization=X:account=Y:namespace=Z)",
      "required": true
    },
    {
      "name": "cluster_name",
      "description": "The name of the GKE cluster",
      "required": true
    },
    {
      "name": "location",
      "description": "The location where the GKE cluster is deployed (zone or region, e.g., 'us-central1-a', 'us-west1')",
      "required": true
    },
    {
      "name": "public_gateway_name",
      "description": "Name of the public gateway",
      "required": true
    },
    {
      "name": "traffic_manager_version",
      "description": "No default: every install pins this deliberately — see VERSIONS.md. Tag for the traffic manager sidecar container",
      "required": true
    },
    {
      "name": "gateway_namespace",
      "description": "Kubernetes namespace where the gateway is deployed",
      "required": false
    },
    {
      "name": "private_gateway_name",
      "description": "Name of the private gateway",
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
      "name": "service_to_service_enabled",
      "description": "Enable communication through cluster-local URLs. Each scope gets a URL like http://my-app-my-scope.nullplatform.svc.cluster.local:8080 that other apps in the same cluster can call without leaving it. Off by default",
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
  "hash": "589a365c72d47e7eed74ed448caa98a8"
}
END_AI_METADATA -->
