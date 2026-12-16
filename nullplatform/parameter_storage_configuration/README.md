# Module: parameter_storage_configuration

## Description

Configures a nullplatform provider config resource for parameter storage backends, supporting AWS Secrets Manager, AWS Systems Manager Parameter Store and GCP Secret Manager

## Architecture

The module creates a single nullplatform_provider_config resource named parameter_store_configuration, wiring the nrn, type, and dimensions inputs directly into the resource. Type-specific attribute defaults are defined in local.type_defaults and merged with caller-supplied overrides in local.type_overrides, then serialized via jsonencode() into the resource's attributes field. The resolved provider_config_id is surfaced as an output for downstream consumption.

## Features

- Creates a nullplatform_provider_config resource anchored to a given NRN with type-aware attribute defaults
- Supports AWS Secrets Manager backend with secret-scoped sensibility defaults and optional customer-managed KMS key
- Supports AWS Systems Manager Parameter Store backend with non_secret sensibility and configurable SSM tier (Standard, Advanced, Intelligent-Tiering)
- Supports GCP Secret Manager backend with secret sensibility, a required project, a configurable secret id prefix and optional user-managed replica locations
- Merges caller-supplied overrides on top of per-type defaults to prevent attribute drift
- Restricts applies_to values to valid entries (secret, non_secret) with non-empty list enforcement
- Rejects settings that do not belong to the selected type, such as tier outside aws-parameter-store or project_id outside gcp-secret-manager
- Accepts dimension map for environment-scoped or multi-tenant provider config targeting

## Basic Usage

```hcl
module "parameter_storage_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/parameter_storage_configuration?ref=v9.29.0"

  nrn  = "your-nrn"
  type = "your-type"
}
```

### Usage with AWS Secrets Manager

```hcl
module "parameter_storage_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/parameter_storage_configuration?ref=v9.29.0"

  nrn  = "your-nrn"
  type = "aws-secrets-manager"
}
```

### Usage with AWS Parameter Store

```hcl
module "parameter_storage_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/parameter_storage_configuration?ref=v9.29.0"

  nrn  = "your-nrn"
  tier = "your-tier"  # Required when type = "aws-parameter-store"
  type = "aws-parameter-store"
}
```

### Usage with GCP Secret Manager

```hcl
module "parameter_storage_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/parameter_storage_configuration?ref=v9.29.0"

  nrn        = "your-nrn"
  type       = "gcp-secret-manager"
  project_id = "your-project-id" # Required when type = "gcp-secret-manager"

  # Optional
  name_prefix       = "nullplatform" # Keep it fixed once values exist
  replica_locations = ["us-east1"]   # Empty or null for automatic replication
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.parameter_storage_configuration.provider_config_id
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
| <a name="provider_nullplatform"></a> [nullplatform](#provider\_nullplatform) | 0.0.96 |

## Resources

| Name | Type |
|------|------|
| [nullplatform_provider_config.parameter_store_configuration](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/provider_config) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_applies_to"></a> [applies\_to](#input\_applies\_to) | Which parameters this backend stores: any of secret, non\_secret. Defaults to the spec's own default for the type — ["secret"] for aws-secrets-manager and gcp-secret-manager, ["non\_secret"] for aws-parameter-store. | `list(string)` | `null` | no |
| <a name="input_dimensions"></a> [dimensions](#input\_dimensions) | Dimension values for this instance (e.g. { environment = "production" }). | `map(string)` | `{}` | no |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | AWS types only. Customer-managed KMS key ARN or alias. If empty, the service's AWS-managed key is used (aws/secretsmanager for aws-secrets-manager, alias/aws/ssm for aws-parameter-store). | `string` | `""` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | gcp-secret-manager only. Prefix of every secret id the backend creates: letters, digits, '\_' and '-', without '\_\_'. Defaults to nullplatform. Keep it fixed once values exist: the backend looks secrets up by it. | `string` | `null` | no |
| <a name="input_nrn"></a> [nrn](#input\_nrn) | NRN where this parameter-storage instance (provider config) is anchored. | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | gcp-secret-manager only, and required for it. GCP project that holds the secrets. | `string` | `null` | no |
| <a name="input_replica_locations"></a> [replica\_locations](#input\_replica\_locations) | gcp-secret-manager only. Regions to replicate each secret to (user-managed replication). Empty or null (default) uses automatic replication. | `list(string)` | `null` | no |
| <a name="input_tier"></a> [tier](#input\_tier) | aws-parameter-store only. SSM parameter tier: Standard (free up to 10,000 parameters), Advanced (larger values, billed per parameter) or Intelligent-Tiering. Defaults to Standard. | `string` | `null` | no |
| <a name="input_type"></a> [type](#input\_type) | Provider specification slug this configuration targets. Determines which default attribute shape is applied — see README for the supported types and their payloads. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_provider_config_id"></a> [provider\_config\_id](#output\_provider\_config\_id) | ID of the created provider config (parameter-storage instance). |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "parameter_storage_configuration",
  "description": "Configures a nullplatform provider config resource for parameter storage backends, supporting AWS Secrets Manager, AWS Systems Manager Parameter Store and GCP Secret Manager",
  "architecture": "The module creates a single nullplatform_provider_config resource named parameter_store_configuration, wiring the nrn, type, and dimensions inputs directly into the resource. Type-specific attribute defaults are defined in local.type_defaults and merged with caller-supplied overrides in local.type_overrides, then serialized via jsonencode() into the resource's attributes field. The resolved provider_config_id is surfaced as an output for downstream consumption.",
  "features": [
    "Creates a nullplatform_provider_config resource anchored to a given NRN with type-aware attribute defaults",
    "Supports AWS Secrets Manager backend with secret-scoped sensibility defaults and optional customer-managed KMS key",
    "Supports AWS Systems Manager Parameter Store backend with non_secret sensibility and configurable SSM tier (Standard, Advanced, Intelligent-Tiering)",
    "Supports GCP Secret Manager backend with secret sensibility, a required project, a configurable secret id prefix and optional user-managed replica locations",
    "Merges caller-supplied overrides on top of per-type defaults to prevent attribute drift",
    "Restricts applies_to values to valid entries (secret, non_secret) with non-empty list enforcement",
    "Rejects settings that do not belong to the selected type, such as tier outside aws-parameter-store or project_id outside gcp-secret-manager",
    "Accepts dimension map for environment-scoped or multi-tenant provider config targeting"
  ],
  "inputs": [
    {
      "name": "nrn",
      "description": "NRN where this parameter-storage instance (provider config) is anchored.",
      "required": true
    },
    {
      "name": "type",
      "description": "Provider specification slug this configuration targets. Determines which default attribute shape is applied — see README for the supported types and their payloads.",
      "required": true
    },
    {
      "name": "applies_to",
      "description": "Which parameters this backend stores: any of secret, non_secret. Defaults to the spec's own default for the type — [\\",
      "required": false
    },
    {
      "name": "tier",
      "description": "aws-parameter-store only. SSM parameter tier: Standard (free up to 10,000 parameters), Advanced (larger values, billed per parameter) or Intelligent-Tiering. Defaults to Standard.",
      "required": false
    },
    {
      "name": "kms_key_id",
      "description": "AWS types only. Customer-managed KMS key ARN or alias. If empty, the service's AWS-managed key is used (aws/secretsmanager for aws-secrets-manager, alias/aws/ssm for aws-parameter-store).",
      "required": false
    },
    {
      "name": "project_id",
      "description": "gcp-secret-manager only, and required for it. GCP project that holds the secrets.",
      "required": false
    },
    {
      "name": "name_prefix",
      "description": "gcp-secret-manager only. Prefix of every secret id the backend creates: letters, digits, '_' and '-', without '__'. Defaults to nullplatform. Keep it fixed once values exist: the backend looks secrets up by it.",
      "required": false
    },
    {
      "name": "replica_locations",
      "description": "gcp-secret-manager only. Regions to replicate each secret to (user-managed replication). Empty or null (default) uses automatic replication.",
      "required": false
    },
    {
      "name": "dimensions",
      "description": "Dimension values for this instance (e.g. { environment = \\",
      "required": false
    }
  ],
  "outputs": [
    "provider_config_id"
  ],
  "hash": "63e400ed59685faa5bcc7346d4386a7f"
}
END_AI_METADATA -->
