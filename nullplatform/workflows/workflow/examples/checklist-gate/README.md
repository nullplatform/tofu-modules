# Module: checklist-gate

## Description

Creates a NullPlatform workflow module that serves external checklist items by wiring a workflow definition to a checklist specification with matching trigger kinds

## Architecture

The module instantiates a workflow resource via the nullplatform provider using a YAML definition file decoded at plan time, exposing checklist_item_kinds outputs that map trigger step names to their kind identifiers. A nullplatform_checklist_specification resource consumes the workflow module's checklist_item_kinds output to bind the external item's kind field, ensuring the checklist is only published once the workflow is listening. Inputs such as nrn, key, name, description, folder, and definition flow directly into the workflow module, while the checklist specification encodes its item definition as JSON referencing the module output.

## Features

- Creates a NullPlatform workflow from a YAML definition file using yamldecode to preserve native workflow expressions
- Exposes checklist_item_kinds output mapping step names to kind identifiers for downstream checklist binding
- Creates a nullplatform_checklist_specification with an external gate item linked to the workflow trigger kind
- Outputs workflow ID and checklist version ID for use in approval action configurations
- Organizes workflows under configurable folder paths for governance structure

## Basic Usage

```hcl
module "checklist-gate" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/workflows/workflow/examples/checklist-gate?ref=v9.28.0"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.checklist-gate.workflow_id
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | >= 0.0.114 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_nullplatform"></a> [nullplatform](#provider\_nullplatform) | >= 0.0.114 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_payments_gate_workflow"></a> [payments\_gate\_workflow](#module\_payments\_gate\_workflow) | ../../ | n/a |

## Resources

| Name | Type |
|------|------|
| [nullplatform_checklist_specification.payments_gate](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/checklist_specification) | resource |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_checklist_version_id"></a> [checklist\_version\_id](#output\_checklist\_version\_id) | The version an approval action links to. |
| <a name="output_workflow_id"></a> [workflow\_id](#output\_workflow\_id) | The workflow that serves the checklist's external item. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "checklist-gate",
  "description": "Creates a NullPlatform workflow module that serves external checklist items by wiring a workflow definition to a checklist specification with matching trigger kinds",
  "architecture": "The module instantiates a workflow resource via the nullplatform provider using a YAML definition file decoded at plan time, exposing checklist_item_kinds outputs that map trigger step names to their kind identifiers. A nullplatform_checklist_specification resource consumes the workflow module's checklist_item_kinds output to bind the external item's kind field, ensuring the checklist is only published once the workflow is listening. Inputs such as nrn, key, name, description, folder, and definition flow directly into the workflow module, while the checklist specification encodes its item definition as JSON referencing the module output.",
  "features": [
    "Creates a NullPlatform workflow from a YAML definition file using yamldecode to preserve native workflow expressions",
    "Exposes checklist_item_kinds output mapping step names to kind identifiers for downstream checklist binding",
    "Creates a nullplatform_checklist_specification with an external gate item linked to the workflow trigger kind",
    "Outputs workflow ID and checklist version ID for use in approval action configurations",
    "Organizes workflows under configurable folder paths for governance structure"
  ],
  "inputs": [],
  "outputs": [
    "workflow_id",
    "checklist_version_id"
  ],
  "hash": "1cc7cfeb5a18837600b4ca912fdc9081"
}
END_AI_METADATA -->
