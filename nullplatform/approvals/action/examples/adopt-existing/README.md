# Module: adopt-existing

## Description

Demonstrates adopting an existing nullplatform approval action and its associated checklist specification into Terraform state using import and moved blocks

## Architecture

The example composes two modules: a checklist module that manages a nullplatform_checklist_specification resource, and an approval module that manages a nullplatform_approval_action and a nullplatform_approval_action_checklist_specification_association resource. The checklist module's current_version_id output is wired into the approval module's checklist.specification_id input, linking the specification to the action. Import blocks bring the existing API resources into state, and a moved block relocates the previously standalone nullplatform_approval_action into the module's resource address.

## Features

- Imports existing nullplatform_checklist_specification into Terraform state without recreating it
- Imports existing nullplatform_approval_action_checklist_specification_association into Terraform state
- Relocates a standalone nullplatform_approval_action resource into a child module using a moved block
- Wires checklist specification version ID from the checklist module into the approval action module
- Configures approval action with entity, action type, and dimension-scoped targeting for production deployments

## Basic Usage

```hcl
module "adopt-existing" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/action/examples/adopt-existing?ref=v9.27.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.adopt-existing.id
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
| <a name="module_payments_prod_gate"></a> [payments\_prod\_gate](#module\_payments\_prod\_gate) | ../../../checklist | n/a |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "adopt-existing",
  "description": "Demonstrates adopting an existing nullplatform approval action and its associated checklist specification into Terraform state using import and moved blocks",
  "architecture": "The example composes two modules: a checklist module that manages a nullplatform_checklist_specification resource, and an approval module that manages a nullplatform_approval_action and a nullplatform_approval_action_checklist_specification_association resource. The checklist module's current_version_id output is wired into the approval module's checklist.specification_id input, linking the specification to the action. Import blocks bring the existing API resources into state, and a moved block relocates the previously standalone nullplatform_approval_action into the module's resource address.",
  "features": [
    "Imports existing nullplatform_checklist_specification into Terraform state without recreating it",
    "Imports existing nullplatform_approval_action_checklist_specification_association into Terraform state",
    "Relocates a standalone nullplatform_approval_action resource into a child module using a moved block",
    "Wires checklist specification version ID from the checklist module into the approval action module",
    "Configures approval action with entity, action type, and dimension-scoped targeting for production deployments"
  ],
  "inputs": [],
  "outputs": [],
  "hash": "873a9b0bafec548c979b27e4660c6c69"
}
END_AI_METADATA -->
