# Module: every_action

## Description

Creates nullplatform approval action modules for each provided action, mapping them to checklist specifications and outputting the resulting entities

## Architecture

The module uses a for_each loop over a toset of action strings to instantiate multiple instances of a parent nullplatform module, one per action value. Each instance receives a hardcoded NRN identifier, the action value, and a checklist configuration referencing a specification ID with a deny-on-fail policy. The outputs collect all resulting entity values into a map keyed by action name, using a for expression over the module instances.

## Features

- Creates one nullplatform approval module instance per unique action string via for_each
- Configures checklist specifications with a deny-on-fail policy for each action
- Outputs a consolidated map of entities keyed by action name for downstream consumption
- Supports multiple concurrent action approvals through dynamic set-based iteration

## Basic Usage

```hcl
module "every_action" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/approvals/action/tests/fixtures/every_action?ref=v9.26.0"

  actions = "your-actions"
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.every_action.entities
}
```

<!-- BEGIN_TF_DOCS -->


## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_action"></a> [action](#module\_action) | ../../.. | n/a |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_actions"></a> [actions](#input\_actions) | n/a | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_entities"></a> [entities](#output\_entities) | n/a |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "every_action",
  "description": "Creates nullplatform approval action modules for each provided action, mapping them to checklist specifications and outputting the resulting entities",
  "architecture": "The module uses a for_each loop over a toset of action strings to instantiate multiple instances of a parent nullplatform module, one per action value. Each instance receives a hardcoded NRN identifier, the action value, and a checklist configuration referencing a specification ID with a deny-on-fail policy. The outputs collect all resulting entity values into a map keyed by action name, using a for expression over the module instances.",
  "features": [
    "Creates one nullplatform approval module instance per unique action string via for_each",
    "Configures checklist specifications with a deny-on-fail policy for each action",
    "Outputs a consolidated map of entities keyed by action name for downstream consumption",
    "Supports multiple concurrent action approvals through dynamic set-based iteration"
  ],
  "inputs": [
    {
      "name": "actions",
      "description": "",
      "required": true
    }
  ],
  "outputs": [
    "entities"
  ],
  "hash": "d9e39e5fa1e1075a62d95cbf0a4dc61c"
}
END_AI_METADATA -->
