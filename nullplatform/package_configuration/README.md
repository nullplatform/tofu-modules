# Module: package_configuration

## Description

Configures an installed nullplatform package for a place, an NRN and its dimensions, by running the manifest its installed version keeps

## Architecture

A `nullplatform_package` data source finds the package by its slug among the packages visible at the place's NRN. A `nullplatform_package_configuration` resource then configures the place the way `np package configure` does: the platform runs the manifest the installed version keeps, creates what it says for configure at the NRN and dimensions with the given values filled in, runs the tasks of its configure hooks on the machine running the apply, and records the place with what it created. `package_version` is wired to `package_installation`'s `installed_version`, so the place waits for the installation and is configured again when the installation moves to another version. Destroying the module removes what configuring created there, the last created first, and then the place. Outputs surface the configuration ID, its installation, the place, its status and version, and what configuring created and its tasks answered.

## Features

- Looks the package up by slug as visible at the place's NRN, the way it is installed
- Configures one place per module call: an NRN alone, or an NRN with dimensions such as an environment
- Passes the package's values for the place as given, one group per form the package brings, and configures the place again when they change
- Follows the installation's version through package_version, configuring the place again when the installation moves
- Runs the tasks of the manifest's configure hooks on the machine running the apply, or leaves them out with no_hooks
- Uses components that already exist instead of creating them, through imports
- Reports the place's status, version, what configuring created and what the package's tasks answered

## Basic Usage

```hcl
module "package_installation" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/package_installation?ref=v9.30.1"

  nrn             = "organization=1:account=2"
  package_slug    = "your-package-slug"
  package_version = "1.2.3"
}

module "package_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/package_configuration?ref=v9.30.1"

  nrn             = "organization=1:account=2:namespace=3"
  package_slug    = "your-package-slug"
  package_version = module.package_installation.installed_version
  dimensions      = { environment = "production" }

  values = {
    settings = { size = "large" }
    channel  = { selector = { cluster = "production" } }
  }
}
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.package_configuration.configuration_id
}
```

## What the machine running the apply needs

The package's own tasks, the hooks its manifest names for configure, run on the machine running the apply, from the commit the installed version pins. It needs `git`, read access to the package's repository and `mise`. With `no_hooks = true` no task runs and none of the three is needed.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | >= 0.0.115 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_nullplatform"></a> [nullplatform](#provider\_nullplatform) | >= 0.0.115 |

## Resources

| Name | Type |
|------|------|
| [nullplatform_package_configuration.this](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/package_configuration) | resource |
| [nullplatform_package.this](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/data-sources/package) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_dimensions"></a> [dimensions](#input\_dimensions) | Dimensions of the place, e.g. { environment = "production" }. Empty configures everything under nrn. Changing them configures another place. | `map(string)` | `{}` | no |
| <a name="input_imports"></a> [imports](#input\_imports) | Components already there that this configuration must use instead of creating, by their name in the package's manifest, e.g. { channel = "<id>" }. Each is used as it is, and removing the place leaves it. | `map(string)` | `{}` | no |
| <a name="input_no_hooks"></a> [no\_hooks](#input\_no\_hooks) | Leave out what the package's own tasks (the hooks of its manifest) make, when the place is configured and when it is removed. False runs them on the machine running the apply, which then needs git, read access to the package's repository and mise. | `bool` | `false` | no |
| <a name="input_nrn"></a> [nrn](#input\_nrn) | NRN of the place the package is configured for (an organization, account, namespace or application). The package must be installed there or above. | `string` | n/a | yes |
| <a name="input_package_slug"></a> [package\_slug](#input\_package\_slug) | Slug of the installed package. | `string` | n/a | yes |
| <a name="input_package_version"></a> [package\_version](#input\_package\_version) | Version of the package the place is configured with: the version of the installation that governs it. Wire it to package\_installation's installed\_version: the place then waits for the installation and is configured again when the installation moves. A version the installation is not on is refused. Null only reports the version. | `string` | `null` | no |
| <a name="input_values"></a> [values](#input\_values) | The package's values for this place, by the names its manifest reads them: usually one group per form the package brings, laid out as that form is, e.g. { settings = { size = "large" }, channel = { selector = { cluster = "production" } } }. A component the package marks optional and given no values is not created here. The platform does not answer them with the place, so a value changed outside OpenTofu is not seen. | `any` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_configuration_id"></a> [configuration\_id](#output\_configuration\_id) | ID of the place's configuration. |
| <a name="output_dimensions"></a> [dimensions](#output\_dimensions) | Dimensions of the place. |
| <a name="output_installation_id"></a> [installation\_id](#output\_installation\_id) | ID of the installation the place was configured with: the one of the package nearest to nrn. |
| <a name="output_message"></a> [message](#output\_message) | Why configuring did not finish, as the platform or the package's task worded it. Empty when it finished. |
| <a name="output_nrn"></a> [nrn](#output\_nrn) | NRN of the place. |
| <a name="output_outputs"></a> [outputs](#output\_outputs) | What the package's own tasks answered while configuring the place, by the names the package chose. |
| <a name="output_resources"></a> [resources](#output\_resources) | What configuring the place created or adopted: one entry per component of the package's manifest and per task of its hooks, with its resource\_type, name, id and origin. The package owns them. |
| <a name="output_status"></a> [status](#output\_status) | Where the place stands: active, failed or inactive. A failed place is configured again by the next apply. |
| <a name="output_version"></a> [version](#output\_version) | Version of the package the place is configured with. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "package_configuration",
  "description": "Configures an installed nullplatform package for a place, an NRN and its dimensions, by running the manifest its installed version keeps",
  "architecture": "A `nullplatform_package` data source finds the package by its slug among the packages visible at the place's NRN. A `nullplatform_package_configuration` resource then configures the place the way `np package configure` does: the platform runs the manifest the installed version keeps, creates what it says for configure at the NRN and dimensions with the given values filled in, runs the tasks of its configure hooks on the machine running the apply, and records the place with what it created. `package_version` is wired to `package_installation`'s `installed_version`, so the place waits for the installation and is configured again when the installation moves to another version. Destroying the module removes what configuring created there, the last created first, and then the place. Outputs surface the configuration ID, its installation, the place, its status and version, and what configuring created and its tasks answered.",
  "features": [
    "Looks the package up by slug as visible at the place's NRN, the way it is installed",
    "Configures one place per module call: an NRN alone, or an NRN with dimensions such as an environment",
    "Passes the package's values for the place as given, one group per form the package brings, and configures the place again when they change",
    "Follows the installation's version through package_version, configuring the place again when the installation moves",
    "Runs the tasks of the manifest's configure hooks on the machine running the apply, or leaves them out with no_hooks",
    "Uses components that already exist instead of creating them, through imports",
    "Reports the place's status, version, what configuring created and what the package's tasks answered"
  ],
  "inputs": [
    {
      "name": "nrn",
      "description": "NRN of the place the package is configured for (an organization, account, namespace or application). The package must be installed there or above.",
      "required": true
    },
    {
      "name": "package_slug",
      "description": "Slug of the installed package.",
      "required": true
    },
    {
      "name": "dimensions",
      "description": "Dimensions of the place, e.g. { environment = \"production\" }. Empty configures everything under nrn. Changing them configures another place.",
      "required": false
    },
    {
      "name": "values",
      "description": "The package's values for this place, by the names its manifest reads them: usually one group per form the package brings, laid out as that form is, e.g. { settings = { size = \"large\" }, channel = { selector = { cluster = \"production\" } } }. A component the package marks optional and given no values is not created here. The platform does not answer them with the place, so a value changed outside OpenTofu is not seen.",
      "required": false
    },
    {
      "name": "package_version",
      "description": "Version of the package the place is configured with: the version of the installation that governs it. Wire it to package_installation's installed_version: the place then waits for the installation and is configured again when the installation moves. A version the installation is not on is refused. Null only reports the version.",
      "required": false
    },
    {
      "name": "imports",
      "description": "Components already there that this configuration must use instead of creating, by their name in the package's manifest, e.g. { channel = \"<id>\" }. Each is used as it is, and removing the place leaves it.",
      "required": false
    },
    {
      "name": "no_hooks",
      "description": "Leave out what the package's own tasks (the hooks of its manifest) make, when the place is configured and when it is removed. False runs them on the machine running the apply, which then needs git, read access to the package's repository and mise.",
      "required": false
    }
  ],
  "outputs": [
    "configuration_id",
    "installation_id",
    "nrn",
    "dimensions",
    "version",
    "status",
    "message",
    "resources",
    "outputs"
  ],
  "hash": "2f04be10f42458878303d811464ca605"
}
END_AI_METADATA -->
