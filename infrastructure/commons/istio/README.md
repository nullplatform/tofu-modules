# Module: istio

## Description

Installs and configures Istio service mesh on Kubernetes by deploying the istio-base CRDs and istiod control plane via Helm with pinned versions, HA settings, and optional private registry support

## Architecture

The module creates two helm_release resources: helm_release.istio_base deploys the istio-base Helm chart (CRDs and cluster-wide resources) into the target namespace, and helm_release.istiod depends on it and deploys the istiod control plane chart. Input variables flow into istiod's helm_release via set blocks that configure pilot.replicaCount, pilot.autoscaleMin, global.hub, and global.imagePullSecrets, while gateway access log configuration is conditionally injected as a YAML-encoded values block containing an extensionProviders entry in meshConfig. Both releases are configured with atomic, cleanup_on_fail, and wait to ensure rollout integrity.

## Features

- Deploys istio-base Helm chart with CRDs and cluster-wide Istio resources into a configurable namespace
- Deploys istiod control plane Helm chart with explicit dependency on istio-base to enforce correct install order
- Enforces high-availability for istiod by setting both pilot.replicaCount and pilot.autoscaleMin to prevent HPA from scaling below the configured floor
- Configures a structured JSON gateway access log extension provider (np-gateway-access-log) in meshConfig for logs-controller compatibility when enabled
- Supports private image registries by setting global.hub and global.imagePullSecrets on istiod and injected proxies
- Validates that version inputs are non-empty fixed semver strings, rejecting moving references like latest, main, or master
- Configures both Helm releases with atomic installs, cleanup on failure, and 600-second timeouts for reliable rollouts

## Basic Usage

```hcl
module "istio" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/commons/istio?ref=v9.32.0"

  istio_base_version = "your-istio-base-version"
  istiod_version     = "your-istiod-version"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.istio.id
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | ~> 3.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_helm"></a> [helm](#provider\_helm) | 3.1.1 |

## Resources

| Name | Type |
|------|------|
| [helm_release.istio_base](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.istiod](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_gateway_access_log_enabled"></a> [gateway\_access\_log\_enabled](#input\_gateway\_access\_log\_enabled) | Add the np-gateway-access-log extension provider (JSON access log to stdout) to istiod's meshConfig. Required by the logs-controller for scopes without the nginx sidecar (nullplatform/base logging\_istio\_access\_logs\_enabled). | `bool` | `false` | no |
| <a name="input_image_hub"></a> [image\_hub](#input\_image\_hub) | Registry and path Istio images are pulled from, without a tag (e.g., docker.io/istio, or a private mirror such as myregistry.example.com/istio). Sets global.hub, which applies to istiod and to the proxy injected into sidecars and gateways. Defaults to docker.io/istio, where Istio publishes every release. Null keeps the chart default, which in 1.30.x is registry.istio.io/release, retired upstream on 2026-12-16 along with gcr.io/istio-release. | `string` | `"docker.io/istio"` | no |
| <a name="input_image_pull_secrets"></a> [image\_pull\_secrets](#input\_image\_pull\_secrets) | Names of image pull secrets for istiod and for the proxy injected into sidecars and gateways, for a hub that needs credentials (see image\_hub). Sets global.imagePullSecrets. The module does not create them: each must exist in istio-system and in every namespace with injected pods. Empty keeps the chart default. | `list(string)` | `[]` | no |
| <a name="input_istio_base_version"></a> [istio\_base\_version](#input\_istio\_base\_version) | No default: every install pins this deliberately — see VERSIONS.md. Helm chart version for the istio-base component | `string` | n/a | yes |
| <a name="input_istiod_replicas"></a> [istiod\_replicas](#input\_istiod\_replicas) | Number of istiod replicas. Set to 2+ to avoid PDB blocking node drains. Applied to both pilot.replicaCount and pilot.autoscaleMin to prevent the HPA from scaling back to 1. | `number` | `2` | no |
| <a name="input_istiod_version"></a> [istiod\_version](#input\_istiod\_version) | No default: every install pins this deliberately — see VERSIONS.md. Helm chart version for istiod (Istio control plane) | `string` | n/a | yes |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | The Kubernetes namespace where Istio will be installed. | `string` | `"istio-system"` | no |
| <a name="input_repository"></a> [repository](#input\_repository) | The Helm repository URL (e.g., https://blob.istio.io/istio-release/charts). | `string` | `"https://blob.istio.io/istio-release/charts"` | no |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "istio",
  "description": "Installs and configures Istio service mesh on Kubernetes by deploying the istio-base CRDs and istiod control plane via Helm with pinned versions, HA settings, and optional private registry support",
  "architecture": "The module creates two helm_release resources: helm_release.istio_base deploys the istio-base Helm chart (CRDs and cluster-wide resources) into the target namespace, and helm_release.istiod depends on it and deploys the istiod control plane chart. Input variables flow into istiod's helm_release via set blocks that configure pilot.replicaCount, pilot.autoscaleMin, global.hub, and global.imagePullSecrets, while gateway access log configuration is conditionally injected as a YAML-encoded values block containing an extensionProviders entry in meshConfig. Both releases are configured with atomic, cleanup_on_fail, and wait to ensure rollout integrity.",
  "features": [
    "Deploys istio-base Helm chart with CRDs and cluster-wide Istio resources into a configurable namespace",
    "Deploys istiod control plane Helm chart with explicit dependency on istio-base to enforce correct install order",
    "Enforces high-availability for istiod by setting both pilot.replicaCount and pilot.autoscaleMin to prevent HPA from scaling below the configured floor",
    "Configures a structured JSON gateway access log extension provider (np-gateway-access-log) in meshConfig for logs-controller compatibility when enabled",
    "Supports private image registries by setting global.hub and global.imagePullSecrets on istiod and injected proxies",
    "Validates that version inputs are non-empty fixed semver strings, rejecting moving references like latest, main, or master",
    "Configures both Helm releases with atomic installs, cleanup on failure, and 600-second timeouts for reliable rollouts"
  ],
  "inputs": [
    {
      "name": "istio_base_version",
      "description": "No default: every install pins this deliberately — see VERSIONS.md. Helm chart version for the istio-base component",
      "required": true
    },
    {
      "name": "istiod_version",
      "description": "No default: every install pins this deliberately — see VERSIONS.md. Helm chart version for istiod (Istio control plane)",
      "required": true
    },
    {
      "name": "istiod_replicas",
      "description": "Number of istiod replicas. Set to 2+ to avoid PDB blocking node drains. Applied to both pilot.replicaCount and pilot.autoscaleMin to prevent the HPA from scaling back to 1.",
      "required": false
    },
    {
      "name": "image_hub",
      "description": "Registry and path Istio images are pulled from, without a tag (e.g., docker.io/istio, or a private mirror such as myregistry.example.com/istio). Sets global.hub, which applies to istiod and to the proxy injected into sidecars and gateways. Defaults to docker.io/istio, where Istio publishes every release. Null keeps the chart default, which in 1.30.x is registry.istio.io/release, retired upstream on 2026-12-16 along with gcr.io/istio-release.",
      "required": false
    },
    {
      "name": "image_pull_secrets",
      "description": "Names of image pull secrets for istiod and for the proxy injected into sidecars and gateways, for a hub that needs credentials (see image_hub). Sets global.imagePullSecrets. The module does not create them: each must exist in istio-system and in every namespace with injected pods. Empty keeps the chart default.",
      "required": false
    },
    {
      "name": "repository",
      "description": "The Helm repository URL (e.g., https://blob.istio.io/istio-release/charts).",
      "required": false
    },
    {
      "name": "namespace",
      "description": "The Kubernetes namespace where Istio will be installed.",
      "required": false
    },
    {
      "name": "gateway_access_log_enabled",
      "description": "Add the np-gateway-access-log extension provider (JSON access log to stdout) to istiod's meshConfig. Required by the logs-controller for scopes without the nginx sidecar (nullplatform/base logging_istio_access_logs_enabled).",
      "required": false
    }
  ],
  "outputs": [],
  "hash": "1a79ceaa1b67372030f6adb1c5fbc6c3"
}
END_AI_METADATA -->
