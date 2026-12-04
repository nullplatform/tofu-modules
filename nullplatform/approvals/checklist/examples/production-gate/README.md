# Module: production-gate

## Description

Deploys a nullplatform approval process gate with configurable conditions and manual sign-off steps for controlling production deployments

## Architecture

The module instantiates a nullplatform approval process resource via the nullplatform provider, binding it to an NRN scope with a versioned definition object. The definition contains typed items (condition gates and manual approval steps) that are passed directly into the nullplatform resource. The module outputs the resulting current_version_id so that downstream approval action resources can reference the correct gate version.

## Features

- Creates a nullplatform approval process with named condition gates evaluated against build metadata queries
- Configures manual approval steps with required comments and multi-rule validations
- Supports four-eyes validation rules that prevent the requester from self-approving deployments
- Enforces role-based sign-off restrictions via actor effective_roles checks
- Outputs the current version ID for linking to downstream approval action resources

## Basic Usage

```hcl
module "production-gate" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/checklist/examples/production-gate?ref=v9.26.1"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.production-gate.prod_deploy_gate_version_id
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
| <a name="module_prod_deploy_gate"></a> [prod\_deploy\_gate](#module\_prod\_deploy\_gate) | ../../ | n/a |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_prod_deploy_gate_version_id"></a> [prod\_deploy\_gate\_version\_id](#output\_prod\_deploy\_gate\_version\_id) | The version an approval action links to. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "production-gate",
  "description": "Deploys a nullplatform approval process gate with configurable conditions and manual sign-off steps for controlling production deployments",
  "architecture": "The module instantiates a nullplatform approval process resource via the nullplatform provider, binding it to an NRN scope with a versioned definition object. The definition contains typed items (condition gates and manual approval steps) that are passed directly into the nullplatform resource. The module outputs the resulting current_version_id so that downstream approval action resources can reference the correct gate version.",
  "features": [
    "Creates a nullplatform approval process with named condition gates evaluated against build metadata queries",
    "Configures manual approval steps with required comments and multi-rule validations",
    "Supports four-eyes validation rules that prevent the requester from self-approving deployments",
    "Enforces role-based sign-off restrictions via actor effective_roles checks",
    "Outputs the current version ID for linking to downstream approval action resources"
  ],
  "inputs": [],
  "outputs": [
    "prod_deploy_gate_version_id"
  ],
  "hash": "a69337f543ab322beac579de962bec9a"
}
END_AI_METADATA -->
