# Module: unknown_version

## Description

Demonstrates usage of a nullplatform action module with a deployment checklist specification and manual failure handling

## Architecture

A terraform_data resource generates a computed version identifier used to construct a dynamic specification ID. The module block invokes a parent action module (three levels up) passing an NRN identifier, action type, and checklist configuration. The checklist specification_id is derived from the terraform_data.version.id computed attribute, creating an implicit dependency between the version resource and the module invocation.

## Features

- Creates a terraform_data resource to generate a stable computed version identifier at apply time
- Configures a nullplatform deployment action with a dynamically constructed checklist specification ID
- Sets manual failure handling for checklist enforcement on deployment creation
- Wires computed resource attributes into module inputs to handle unknown values until apply

## Basic Usage

```hcl
module "unknown_version" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/action/tests/fixtures/unknown_version?ref=v9.28.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.unknown_version.id
}
```

<!-- BEGIN_TF_DOCS -->


## Providers

| Name | Version |
|------|---------|
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_action"></a> [action](#module\_action) | ../../.. | n/a |

## Resources

| Name | Type |
|------|------|
| [terraform_data.version](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "unknown_version",
  "description": "Demonstrates usage of a nullplatform action module with a deployment checklist specification and manual failure handling",
  "architecture": "A terraform_data resource generates a computed version identifier used to construct a dynamic specification ID. The module block invokes a parent action module (three levels up) passing an NRN identifier, action type, and checklist configuration. The checklist specification_id is derived from the terraform_data.version.id computed attribute, creating an implicit dependency between the version resource and the module invocation.",
  "features": [
    "Creates a terraform_data resource to generate a stable computed version identifier at apply time",
    "Configures a nullplatform deployment action with a dynamically constructed checklist specification ID",
    "Sets manual failure handling for checklist enforcement on deployment creation",
    "Wires computed resource attributes into module inputs to handle unknown values until apply"
  ],
  "inputs": [],
  "outputs": [],
  "hash": "f8103ad199b8ba0e1bd33f5ce32d531f"
}
END_AI_METADATA -->
