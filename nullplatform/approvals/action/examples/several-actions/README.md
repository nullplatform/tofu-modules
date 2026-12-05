# Module: several-actions

## Description

Demonstrates attaching a shared checklist version to multiple approval actions across development and staging environments using setproduct for combinatorial key generation

## Architecture

The example instantiates the checklist module to create a reusable nonprod-sizing checklist with a condition item, then uses setproduct to generate a local map of action/environment pairs. The nullplatform_approval_action resources (via the parent module) are created with for_each over those pairs, each referencing the same checklist specification_id from module.nonprod_sizing.current_version_id. Outputs expose the resulting approval action IDs keyed by the action/environment string.

## Features

- Creates a shared checklist with a gate condition enforcing a maximum of 2 auto-scaling instances at minimum
- Generates combinatorial action/environment pairs using setproduct for scope:create and scope:write across development and staging
- Attaches the same checklist version to all four approval actions via specification_id
- Configures on_fail = deny to reject scope changes that exceed the size constraint
- Outputs a map of approval action IDs keyed by action/environment pair for downstream reference

## Basic Usage

```hcl
module "several-actions" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/action/examples/several-actions?ref=v9.27.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.several-actions.nonprod_sizing_approval_ids
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | >= 0.0.106 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_nonprod_sizing"></a> [nonprod\_sizing](#module\_nonprod\_sizing) | ../../../checklist | n/a |
| <a name="module_nonprod_sizing_approval"></a> [nonprod\_sizing\_approval](#module\_nonprod\_sizing\_approval) | ../../ | n/a |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_nonprod_sizing_approval_ids"></a> [nonprod\_sizing\_approval\_ids](#output\_nonprod\_sizing\_approval\_ids) | Id of each approval action, by key. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "several-actions",
  "description": "Demonstrates attaching a shared checklist version to multiple approval actions across development and staging environments using setproduct for combinatorial key generation",
  "architecture": "The example instantiates the checklist module to create a reusable nonprod-sizing checklist with a condition item, then uses setproduct to generate a local map of action/environment pairs. The nullplatform_approval_action resources (via the parent module) are created with for_each over those pairs, each referencing the same checklist specification_id from module.nonprod_sizing.current_version_id. Outputs expose the resulting approval action IDs keyed by the action/environment string.",
  "features": [
    "Creates a shared checklist with a gate condition enforcing a maximum of 2 auto-scaling instances at minimum",
    "Generates combinatorial action/environment pairs using setproduct for scope:create and scope:write across development and staging",
    "Attaches the same checklist version to all four approval actions via specification_id",
    "Configures on_fail = deny to reject scope changes that exceed the size constraint",
    "Outputs a map of approval action IDs keyed by action/environment pair for downstream reference"
  ],
  "inputs": [],
  "outputs": [
    "nonprod_sizing_approval_ids"
  ],
  "hash": "54e21b4ce2677f3277aa86140a10b48a"
}
END_AI_METADATA -->
