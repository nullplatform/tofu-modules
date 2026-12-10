# Module: single-action

## Description

Demonstrates a production deployment gate using a nullplatform checklist-based approval action with automated and manual review steps

## Architecture

The example composes two modules: the checklist module creates a nullplatform checklist resource with a versioned definition containing condition and manual gate items, while the parent approval module creates a nullplatform approval action resource linked to the checklist's current version ID. The checklist module output current_version_id is passed directly into the approval module's checklist.specification_id input, wiring the two resources together within the same apply. The nullplatform provider authenticates via the NULLPLATFORM_API_KEY environment variable and targets a specific NRN scope for each resource.

## Features

- Creates a nullplatform checklist with automated line-coverage condition gates and manual peer sign-off steps
- Creates a nullplatform approval action scoped to a specific namespace NRN and deployment:create event
- Links the approval action to the checklist's current version ID so re-publishing the checklist updates the gate in the same apply
- Configures on_fail behavior as manual review so failed gates route to human reviewers with notifications
- Restricts gate enforcement to the production environment dimension via dimension filtering

## Basic Usage

```hcl
module "single-action" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/action/examples/single-action?ref=v9.28.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.single-action.payments_prod_approval_id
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
| <a name="module_payments_prod_approval"></a> [payments\_prod\_approval](#module\_payments\_prod\_approval) | ../../ | n/a |
| <a name="module_prod_deploy_gate"></a> [prod\_deploy\_gate](#module\_prod\_deploy\_gate) | ../../../checklist | n/a |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_payments_prod_approval_id"></a> [payments\_prod\_approval\_id](#output\_payments\_prod\_approval\_id) | Id of the approval action. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "single-action",
  "description": "Demonstrates a production deployment gate using a nullplatform checklist-based approval action with automated and manual review steps",
  "architecture": "The example composes two modules: the checklist module creates a nullplatform checklist resource with a versioned definition containing condition and manual gate items, while the parent approval module creates a nullplatform approval action resource linked to the checklist's current version ID. The checklist module output current_version_id is passed directly into the approval module's checklist.specification_id input, wiring the two resources together within the same apply. The nullplatform provider authenticates via the NULLPLATFORM_API_KEY environment variable and targets a specific NRN scope for each resource.",
  "features": [
    "Creates a nullplatform checklist with automated line-coverage condition gates and manual peer sign-off steps",
    "Creates a nullplatform approval action scoped to a specific namespace NRN and deployment:create event",
    "Links the approval action to the checklist's current version ID so re-publishing the checklist updates the gate in the same apply",
    "Configures on_fail behavior as manual review so failed gates route to human reviewers with notifications",
    "Restricts gate enforcement to the production environment dimension via dimension filtering"
  ],
  "inputs": [],
  "outputs": [
    "payments_prod_approval_id"
  ],
  "hash": "5b6482abe5ac1f632a29330a7bdcc008"
}
END_AI_METADATA -->
