# Module: webhook-trigger

## Description

Deploys a nullplatform workflow triggered by a webhook and exposes the sensitive webhook URLs as outputs

## Architecture

The module instantiates a parent nullplatform workflow module by passing a key, name, and a YAML-decoded workflow definition file. The parent module communicates with the nullplatform provider (sourced from nullplatform/nullplatform) to register the workflow and its webhook alias, internally creating nullplatform workflow and trigger resources. The webhook URL, which contains a capability token, is surfaced as a sensitive output from the child module and re-exported by this example module.

## Features

- Registers a nullplatform workflow with a webhook trigger using the nullplatform provider
- Loads workflow definition from a YAML file using file() to preserve native workflow expression syntax
- Exposes webhook URLs as sensitive outputs to protect embedded capability tokens
- Demonstrates integration with the parent nullplatform workflow module via module composition

## Basic Usage

```hcl
module "webhook-trigger" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/workflows/workflow/examples/webhook-trigger?ref=v9.27.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.webhook-trigger.webhook_urls
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | >= 0.0.114 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_notify"></a> [notify](#module\_notify) | ../../ | n/a |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_webhook_urls"></a> [webhook\_urls](#output\_webhook\_urls) | Webhook URL of each trigger, by trigger id. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "webhook-trigger",
  "description": "Deploys a nullplatform workflow triggered by a webhook and exposes the sensitive webhook URLs as outputs",
  "architecture": "The module instantiates a parent nullplatform workflow module by passing a key, name, and a YAML-decoded workflow definition file. The parent module communicates with the nullplatform provider (sourced from nullplatform/nullplatform) to register the workflow and its webhook alias, internally creating nullplatform workflow and trigger resources. The webhook URL, which contains a capability token, is surfaced as a sensitive output from the child module and re-exported by this example module.",
  "features": [
    "Registers a nullplatform workflow with a webhook trigger using the nullplatform provider",
    "Loads workflow definition from a YAML file using file() to preserve native workflow expression syntax",
    "Exposes webhook URLs as sensitive outputs to protect embedded capability tokens",
    "Demonstrates integration with the parent nullplatform workflow module via module composition"
  ],
  "inputs": [],
  "outputs": [
    "webhook_urls"
  ],
  "hash": "1e24789c3c36e09d85d03b167a698edd"
}
END_AI_METADATA -->
