# Module: package_configuration

## Description

Configures an installed nullplatform package for one place: the package's values there

## Architecture

A package is installed once in an organization (`package_installation`) and configured once per place, an NRN and usually dimensions. This module runs `np package configure` for that place from a `terraform_data` resource. The command reads the manifest the installed version keeps and creates the components it marks `"phase": "configure"`, such as the values and the channel to the agent, each by its resource type's API, and runs the tasks its configure hooks name, so the module knows nothing of any one package. What is given (the place, the values, imports) travels in the command's environment, never in the shell command. A change of what the package gets there runs the command again, which updates what the place already has; a change of the place itself (its NRN or dimensions) removes the old place and configures the new one. Destroying the module runs `np package unconfigure`. What the installation records for the place is read back with `np package status` and given as outputs.

## Features

- Configures a package for an NRN and its dimensions with one call per place
- Takes everything the place gives as the package's own values, as its manifest names them. A package with a worker asks for the tags of the agent that serves the place among them (for instance `channel = { selector = { cluster = "your-cluster" } }`); the module has no input of its own for it
- Passes the package's values as one JSON document with their types, one group per form the package brings
- Uses components that already exist instead of creating them, by name (`imports`)
- Runs the package's own tasks from the package's own source, which the version pins and the command fetches: `mise` and `git` with read access to that repository on the machine running the apply, and no Docker (`run_hooks = false` leaves them out)
- Runs again when the values or the installed version change, without removing the place
- Removes the place on destroy: what configuring created there is removed, what it only used is left
- Gives what the place's configuration records as outputs: `status`, `version`, `resources` (each with its id and ref) and `outputs` (what the package's tasks noted)

## Basic Usage

```hcl
module "package_configuration" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/package_configuration?ref=v9.18.0"

  nrn          = "your-nrn"
  package_slug = "your-package-slug"
  dimensions   = { environment = "production" }

  # everything the place gives is one of the package's values, as its manifest names them:
  # a group per form, and the tags of the agent that serves the place when it has a worker
  values = {
    scope     = { networking = { domain_name = "example.com" } }
    placement = { cluster = { namespace = "apps" } }
    channel   = { selector = { cluster = "your-cluster" } }
  }
}
```

Two places on one cluster:

```hcl
module "package_configuration" {
  for_each = { development = "dev.example.com", staging = "stg.example.com" }
  source   = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/package_configuration?ref=v9.18.0"

  nrn          = "your-nrn"
  package_slug = "your-package-slug"
  dimensions   = { environment = each.key }
  values       = { scope = { networking = { domain_name = each.value } } }
}
```

## Using Outputs

```hcl
# What the package's own tasks noted on the place's record, by the names the package chose
output "placeholder_image" {
  value = module.package_configuration.outputs["placeholder_image"]
}

# What was created there, each with its id and its ref
locals {
  channel_id = one([for resource in module.package_configuration.resources : resource.id if resource.name == "channel"])
}

# Wait for the place before something that needs it
resource "example_resource" "this" {
  depends_on = [module.package_configuration]
}
```

## What to know

- The machine running the apply needs `np`, a version that has `package configure` and `package unconfigure`, and credentials: `NP_API_KEY` in its environment or `np_api_key`. A package that brings tasks of its own also needs `mise`, which installs the tools those tasks declare; the tasks run as whoever runs the apply, with their cloud credentials and kubectl context, and `git` with read access to the package's repository: its tasks run the source the version pins.
- What the command creates is not in the state. The place's configuration records it, and this module's outputs read it from there, on every plan too: `read_record = false` turns that off where `np` is not available at plan time.
- Use a package's outputs like any module's: `module.package_configuration.outputs["<name>"]`.
- Destroying the configuration removes the place. A new value or version does not: the place is updated where it is.
- A form's values can also be written with `nullplatform_provider_config`, which has state and a destroy: leave that form's group out here and this module configures the rest of the place.
- The package must be installed first, with what its manifest creates on install: `package_installation` with `apply_manifest = true`. Make this module depend on it.
- Give `package_version` the value the installation is given (one variable both read), not `module.package_installation.installed_version`: the provider learns an installation's new version one refresh after it moves, so a place fed from that output is configured again only on the next apply.

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "package_configuration",
  "description": "Configures an installed nullplatform package for one place: the package's values there",
  "architecture": "A package is installed once in an organization (`package_installation`) and configured once per place, an NRN and usually dimensions. This module runs `np package configure` for that place from a `terraform_data` resource. The command reads the manifest the installed version keeps and creates the components it marks `\"phase\": \"configure\"`, such as the values and the channel to the agent, each by its resource type's API, and runs the tasks its configure hooks name, so the module knows nothing of any one package. What is given (the place, the values, imports) travels in the command's environment, never in the shell command. A change of what the package gets there runs the command again, which updates what the place already has; a change of the place itself (its NRN or dimensions) removes the old place and configures the new one. Destroying the module runs `np package unconfigure`. What the installation records for the place is read back with `np package status` and given as outputs.",
  "features": [
    "Configures a package for an NRN and its dimensions with one call per place",
    "Takes everything the place gives as the package's own values, as its manifest names them. A package with a worker asks for the tags of the agent that serves the place among them (for instance `channel = { selector = { cluster = \"your-cluster\" } }`); the module has no input of its own for it",
    "Passes the package's values as one JSON document with their types, one group per form the package brings",
    "Uses components that already exist instead of creating them, by name (`imports`)",
    "Runs the package's own tasks from the package's own source, which the version pins and the command fetches: `mise` and `git` with read access to that repository on the machine running the apply, and no Docker (`run_hooks = false` leaves them out)",
    "Runs again when the values or the installed version change, without removing the place",
    "Removes the place on destroy: what configuring created there is removed, what it only used is left",
    "Gives what the place's configuration records as outputs: `status`, `version`, `resources` (each with its id and ref) and `outputs` (what the package's tasks noted)"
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
      "description": "Dimensions of the place, e.g. { environment = \"production\" }. Empty configures everything under nrn.",
      "required": false
    },
    {
      "name": "values",
      "description": "The package's values for this place: one group per form the package brings, named as the package's manifest names it and laid out as that form is, e.g. { scope = { networking = { domain_name = \"example.com\" } } }. A form the package marks optional and given no group is not configured here. A value left out may be settled by a task of the package, when it brings one for it.",
      "required": false
    },
    {
      "name": "imports",
      "description": "Components already there that this configuration must use instead of creating, by their name in the package's manifest: { channel = \"<id>\" }. Each is used as it is and never written.",
      "required": false
    },
    {
      "name": "package_version",
      "description": "Version of the package that is installed. It is not sent anywhere: when it changes, the configuration runs again, so what the new version's manifest creates on configure is created. Wire it to package_installation's installed_version.",
      "required": false
    },
    {
      "name": "run_hooks",
      "description": "Run the package's own tasks: the components its manifest says a task makes, such as a namespace or an image mirrored into the account. They run on the machine running the apply, as whoever runs it (with their cloud credentials and kubectl context), with mise, which installs the tools the package declares. False leaves those components out, when the place is configured and when it is removed.",
      "required": false
    },
    {
      "name": "package_dir",
      "description": "Directory with the package's files. Only for a package under development: the manifest a published version keeps carries its tasks and their files, so nothing of the package is needed where the apply runs. When given, the manifest is read from there if the version keeps none.",
      "required": false
    },
    {
      "name": "read_record",
      "description": "Read back what the place's configuration records (status, version, resources, outputs) with `np package status`, after the command ran and on every later plan. False leaves those outputs null and needs no `np` at plan time.",
      "required": false
    },
    {
      "name": "np_bin",
      "description": "The `np` command to run: a path when it is not on the PATH of the machine running the apply.",
      "required": false
    },
    {
      "name": "np_api_key",
      "description": "nullplatform API key for `np package configure`. Null uses the NP_API_KEY of the environment running the apply, and then the apply shows what the command did; with a key given here OpenTofu hides the command's output.",
      "required": false
    }
  ],
  "outputs": [
    "id",
    "nrn",
    "dimensions",
    "status",
    "version",
    "outputs",
    "resources"
  ],
  "hash": "63c0d241cc7c46b536dbd0952b13d0e8"
}
END_AI_METADATA -->
