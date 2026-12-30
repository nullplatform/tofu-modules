# Module: scope_definition

## Description

Provisions a nullplatform scope definition by fetching and rendering gomplate templates for service specifications, scope types, action specifications, and optional scope configurations, then creating the corresponding nullplatform resources

## Architecture

The module fetches JSON gomplate templates either from HTTP endpoints (data.http.service_spec_template, data.http.scope_type_template, data.http.action_templates, data.http.scope_configuration_template) or from local disk paths, then processes them through external shell programs (data.external.service_spec, data.external.scope_type, data.external.action_specs) using gomplate and jq. The rendered JSON drives creation of nullplatform_service_specification.from_template, nullplatform_scope_type.from_template, nullplatform_action_specification.from_templates (one per action), nullplatform_provider_specification.from_scope_configuration, and optionally nullplatform_package resources. A null_resource.nrn_patch with a local-exec provisioner calls the np CLI to write metrics and logging provider settings to the NRN when configure_nrn_settings is true.

## Features

- Creates nullplatform_service_specification from a gomplate-rendered service-spec.json.tpl fetched over HTTP or read from a local checkout
- Creates nullplatform_scope_type linked to the service specification using a rendered scope-type-definition.json.tpl template
- Creates one nullplatform_action_specification per action by rendering individual action template files resolved from the service spec or an explicit list
- Patches NRN settings with external metrics and logging provider names via the np CLI using a null_resource local-exec provisioner
- Creates nullplatform_provider_specification from an optional scope-configuration.json.tpl when create_scope_configuration is enabled
- Publishes a versioned nullplatform_package with artifact BOM entries supporting registration, lookup by identity, or explicit resource ID pinning
- Supports extra template environment variables passed to every gomplate render for installation-specific configuration

## Basic Usage

```hcl
module "scope_definition" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/scope_definition?ref=v9.35.0"

  nrn = "your-nrn"
}
```

### Matching the agent image

`repo_path` reaches the templates as `REPO_PATH` (e.g. a legacy channel cmdline). The agent's clone lives under `/root/.np`, or `/home/agent/.np` for `-nonroot` tags, so wire it from the agent module:

```hcl
  repo_path = "${module.agent.np_basepath}/nullplatform/scopes"
```

## Using Outputs

```hcl
# Reference outputs in other resources
resource "example_resource" "this" {
  example_attribute = module.scope_definition.service_specification_id
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_external"></a> [external](#requirement\_external) | ~> 2.3.5 |
| <a name="requirement_null"></a> [null](#requirement\_null) | ~> 3.2.4 |
| <a name="requirement_nullplatform"></a> [nullplatform](#requirement\_nullplatform) | >= 0.0.113 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_external"></a> [external](#provider\_external) | 2.3.5 |
| <a name="provider_http"></a> [http](#provider\_http) | 3.6.1 |
| <a name="provider_null"></a> [null](#provider\_null) | 3.2.4 |
| <a name="provider_nullplatform"></a> [nullplatform](#provider\_nullplatform) | 0.0.113 |

## Resources

| Name | Type |
|------|------|
| [null_resource.nrn_patch](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [nullplatform_action_specification.from_templates](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/action_specification) | resource |
| [nullplatform_artifact.package](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/artifact) | resource |
| [nullplatform_package.this](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/package) | resource |
| [nullplatform_provider_specification.from_scope_configuration](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/provider_specification) | resource |
| [nullplatform_scope_type.from_template](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/scope_type) | resource |
| [nullplatform_service_specification.from_template](https://registry.terraform.io/providers/nullplatform/nullplatform/latest/docs/resources/service_specification) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_action_spec_names"></a> [action\_spec\_names](#input\_action\_spec\_names) | List of action specification template names to fetch and create for scope<br/>operations. Default `null` -> use the `available_actions` array from the<br/>scope's `service-spec.json.tpl` (fetched via `repository_service_spec` /<br/>`service_path`). Set this explicitly only when the spec's list is wrong<br/>for your case or the spec predates the `available_actions` field. | `list(string)` | `null` | no |
| <a name="input_configure_nrn_settings"></a> [configure\_nrn\_settings](#input\_configure\_nrn\_settings) | Write the metrics and logs providers of the scope to the NRN settings at nrn (`np nrn patch`, needs `np` on the machine running the apply). Set to false when the specification is published as a package for other organizations: each one writes its own when it installs the package. | `bool` | `true` | no |
| <a name="input_create_scope_configuration"></a> [create\_scope\_configuration](#input\_create\_scope\_configuration) | Whether to fetch and apply scope-configuration.json.tpl from the template repo. Set to true only if the file exists for this scope. | `bool` | `false` | no |
| <a name="input_create_scope_type"></a> [create\_scope\_type](#input\_create\_scope\_type) | Create the scope type from scope-type-definition.json.tpl at nrn. Set to false when the specification is published as a package for other organizations: each one creates its own scope type when it installs the package, so the publisher's would only duplicate it. | `bool` | `true` | no |
| <a name="input_external_logging_provider"></a> [external\_logging\_provider](#input\_external\_logging\_provider) | Name of the external log provider | `string` | `"external"` | no |
| <a name="input_external_metrics_provider"></a> [external\_metrics\_provider](#input\_external\_metrics\_provider) | Name of the external metrics provider for monitoring integration | `string` | `"externalmetrics"` | no |
| <a name="input_extra_visible_to_nrns"></a> [extra\_visible\_to\_nrns](#input\_extra\_visible\_to\_nrns) | Additional NRNs to add to `visible_to` of the `nullplatform_service_specification`<br/>and `nullplatform_provider_specification` created by this module. The base<br/>visible\_to (the spec template's value for the service\_spec, and `[var.nrn]`<br/>for the provider\_spec) is preserved; this list is appended.<br/><br/>Use case: share a scope\_definition with sibling accounts in the same<br/>organization without duplicating it per account. Example:<br/><br/>  extra\_visible\_to\_nrns = ["organization=1636958496"]<br/><br/>makes the spec consumable by every account under that organization.<br/>Default = [] (no extra visibility, backwards compatible). | `list(string)` | `[]` | no |
| <a name="input_local_specs_path"></a> [local\_specs\_path](#input\_local\_specs\_path) | Absolute path to a local directory holding the scope's `specs/` (the<br/>`service_path` directory of a checkout of the scope repository). When set,<br/>every template is read from disk and the `repository_*` inputs are ignored,<br/>so a stack running from the repository itself (a release publishing its own<br/>package, a private repository) publishes exactly the files of its checkout.<br/>Null (the default) fetches the templates over HTTP. Same contract as<br/>service\_definition's `local_specs_path`. | `string` | `null` | no |
| <a name="input_np_api_key"></a> [np\_api\_key](#input\_np\_api\_key) | Nullplatform API key used for executing local commands (e.g., 'np nrn patch'). Required with configure\_nrn\_settings. | `string` | `null` | no |
| <a name="input_nrn"></a> [nrn](#input\_nrn) | Unique NRN identifier of the environment or resource in nullplatform | `string` | n/a | yes |
| <a name="input_package"></a> [package](#input\_package) | Register this scope definition as a versioned PACKAGE. When set, the module<br/>publishes a package revision whose bill of materials pins the service<br/>specification, every action specification, and the artifacts you list —<br/>so scopes bind to an immutable revision and later template changes never<br/>mutate what already runs.<br/><br/>artifacts: each entry does ONE of:<br/>  • register a new artifact revision — set `meta` (JSON-able object, e.g.<br/>    { registry = "ghcr.io", repository = "acme/img", digest = "sha256:…" });<br/>  • look up one registered elsewhere BY IDENTITY (no ids needed) — set<br/>    `lookup = true` + `meta` with the identity fields (e.g. registry +<br/>    repository for oci\_image, or url for git\_repository); add the<br/>    type's own per-revision field to pin a specific revision (digest,<br/>    formatted "sha256:<64-hex>", or tag, resolving the NEWEST revision<br/>    registered with it, for oci\_image — a moved tag drifts to the new<br/>    digest by design; reference, e.g. a tag, for git\_repository),<br/>    otherwise the latest revision is used. Lookup resolves artifacts<br/>    VISIBLE at var.nrn — owned there, shared by ancestors, or published<br/>    globally with "organization=*" (nullplatform's own scope images) —<br/>    requiring provider >= 0.0.104;<br/>  • pin explicit ids — set `resource_id` + `resource_revision_id`.<br/><br/>The BOM published is exactly what this input describes: remove an artifact<br/>here and it is gone from the next revision. Provider releases before 0.0.104<br/>let the platform merge the previous default revision's components back in,<br/>so a removed artifact (a git source left over from an older layout, say)<br/>silently stayed in every revision published afterwards.<br/><br/>For an "oci\_image" artifact (the default type), `name` defaults to<br/>"worker-image" and meta.registry/meta.repository default to<br/>var.package\_oci\_default\_registry/var.package\_oci\_default\_repository —<br/>the platform's own container-scope worker image — when omitted from<br/>`meta`. Only meta.digest needs setting on every release; every other<br/>artifact type gets no meta defaults (their meta shape is unrelated to a<br/>container registry).<br/><br/>Null (the default) keeps the classic module behavior — no package. | <pre>object({<br/>    slug       = optional(string)          # default: the service specification slug<br/>    name       = optional(string)          # default: var.service_spec_name<br/>    version    = string                    # semver of the revision this configuration publishes<br/>    default    = optional(bool, true)      # promote each published revision to the package default<br/>    tags       = optional(map(string), {}) # release tags: name => version (requires an API with the package release-tag routes)<br/>    visible_to = optional(list(string))    # default: [var.nrn]<br/>    artifacts = optional(list(object({<br/>      name                 = optional(string, "worker-image")<br/>      type                 = optional(string, "oci_image") # oci_image | oras_artifact | git_repository | blob<br/>      meta                 = optional(any)                 # register (lookup=false) or find (lookup=true)<br/>      lookup               = optional(bool, false)         # true: resolve an EXISTING artifact by meta identity<br/>      resource_id          = optional(string)              # …or pin explicit ids<br/>      resource_revision_id = optional(string)<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_package_oci_default_registry"></a> [package\_oci\_default\_registry](#input\_package\_oci\_default\_registry) | Default meta.registry for an oci\_image package artifact whose own meta omits it. See var.package's artifacts docs. | `string` | `"public.ecr.aws"` | no |
| <a name="input_package_oci_default_repository"></a> [package\_oci\_default\_repository](#input\_package\_oci\_default\_repository) | Default meta.repository for an oci\_image package artifact whose own meta omits it — the platform's own container-scope worker image. See var.package's artifacts docs. | `string` | `"nullplatform/scopes/containers"` | no |
| <a name="input_repo_path"></a> [repo\_path](#input\_repo\_path) | Base path to the repository used as context for gomplate template rendering. Must match the agent image: module.agent.np\_basepath followed by /nullplatform/scopes. | `string` | `"/root/.np/nullplatform/scopes"` | no |
| <a name="input_repository_action_templates"></a> [repository\_action\_templates](#input\_repository\_action\_templates) | repository of action template | `string` | `"https://raw.githubusercontent.com/nullplatform/scopes/refs/heads"` | no |
| <a name="input_repository_action_templates_branch"></a> [repository\_action\_templates\_branch](#input\_repository\_action\_templates\_branch) | branch reference of action template | `string` | `"main"` | no |
| <a name="input_repository_scope_template"></a> [repository\_scope\_template](#input\_repository\_scope\_template) | repository of scope template | `string` | `"https://raw.githubusercontent.com/nullplatform/scopes/refs/heads"` | no |
| <a name="input_repository_scope_template_branch"></a> [repository\_scope\_template\_branch](#input\_repository\_scope\_template\_branch) | branch reference of scope template | `string` | `"main"` | no |
| <a name="input_repository_service_spec"></a> [repository\_service\_spec](#input\_repository\_service\_spec) | repository of service spec | `string` | `"https://raw.githubusercontent.com/nullplatform/scopes/refs/heads"` | no |
| <a name="input_repository_service_spec_branch"></a> [repository\_service\_spec\_branch](#input\_repository\_service\_spec\_branch) | branch reference of service spec | `string` | `"main"` | no |
| <a name="input_scope_configuration_name_override"></a> [scope\_configuration\_name\_override](#input\_scope\_configuration\_name\_override) | Optional override for the `name` of the `nullplatform_provider_specification`<br/>created from `scope-configuration.json.tpl` (when `create_scope_configuration = true`).<br/><br/>Default `null` -> use the `name` field from the template, preserving<br/>current behavior. Set to a string when consuming this module from a<br/>setup where the template's name would collide with an existing<br/>org-visible provider\_specification (e.g., a hub/principal account<br/>already registered the canonical "Static Files" / "AWS Lambda" name<br/>org-wide, and a sibling spoke account needs an account-local copy<br/>with a distinct name).<br/><br/>The `slug` is auto-derived server-side from the name; pass a name<br/>that will produce a unique slug per the API uniqueness constraints<br/>(name must be unique across `visible_to` overlaps in the same org).<br/><br/>Example:<br/><br/>  scope\_configuration\_name\_override = "Static Files Galicia 3"<br/><br/>Default = null (no override, backwards compatible). | `string` | `null` | no |
| <a name="input_service_path"></a> [service\_path](#input\_service\_path) | Path within the repository where the service specification files are stored (e.g., 'services/api') | `string` | `"k8s"` | no |
| <a name="input_service_spec_description"></a> [service\_spec\_description](#input\_service\_spec\_description) | Description of the created service or associated scope type | `string` | `"Docker containers on pods"` | no |
| <a name="input_service_spec_name"></a> [service\_spec\_name](#input\_service\_spec\_name) | Name of the service that will be created from the specification template | `string` | `"Containers"` | no |
| <a name="input_service_spec_slug"></a> [service\_spec\_slug](#input\_service\_spec\_slug) | Slug of the service specification. Null (the default) lets the platform<br/>derive it from `service_spec_name`, as it always did. Give one to keep a<br/>namespaced identifier under a plain name: a scope published for every<br/>organization ("AWS Lambda") lives next to the copies organizations already<br/>run under the derived slug only if its own slug differs (`np-aws-lambda`);<br/>channels filter by the specification slug and the agent resolves the<br/>package worker by slug, so equal slugs double-route. The package the<br/>module publishes takes this slug too unless `package.slug` says otherwise.<br/>Lowercase letters and digits joined by single dashes; it never changes<br/>afterwards, so changing it replaces the specification. Requires provider<br/>>= 0.0.113. | `string` | `null` | no |
| <a name="input_template_env_vars"></a> [template\_env\_vars](#input\_template\_env\_vars) | Extra environment variables passed to every gomplate render of the module<br/>(service spec, scope type and action specs), next to the module's built-in<br/>ones. Lets a template read installation-specific settings with<br/>`{{ env.Getenv "KEY" }}`, e.g. `{ LAMBDA_DEPLOYMENT_TYPES = "zip" }`.<br/><br/>Keys must match `^[A-Z_][A-Z0-9_]*$` and cannot be a built-in name (`NRN`,<br/>`SERVICE_SPECIFICATION_ID`, `SERVICE_SLUG`, `SERVICE_PATH`, `REPO_PATH`) or<br/>a process variable (`PATH`, `HOME`, `LD_*`, `DYLD_*`, `GOMPLATE_*`). Values<br/>cannot contain a single quote (they are interpolated inside single quotes<br/>in a shell command). Values are stored in plain text in state: do not pass<br/>secrets. An empty value is seen as unset by `env.Getenv`. Not applied to<br/>`scope-configuration.json.tpl`, which is not rendered by gomplate. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_actions_created"></a> [actions\_created](#output\_actions\_created) | Map of all action specifications created from templates. |
| <a name="output_package_artifacts"></a> [package\_artifacts](#output\_package\_artifacts) | Artifacts registered by this module: name => { resource\_id, resource\_revision\_id }. |
| <a name="output_package_default_version"></a> [package\_default\_version](#output\_package\_default\_version) | The package's default version after apply, or null. |
| <a name="output_package_id"></a> [package\_id](#output\_package\_id) | ID of the package registered from this scope definition, or null when packaging is disabled. |
| <a name="output_package_published_revision_id"></a> [package\_published\_revision\_id](#output\_package\_published\_revision\_id) | Revision UUID published for the configured package version, or null. |
| <a name="output_provider_specification_id"></a> [provider\_specification\_id](#output\_provider\_specification\_id) | The ID of the created provider specification, or null if scope configuration was not fetched |
| <a name="output_provider_specification_slug"></a> [provider\_specification\_slug](#output\_provider\_specification\_slug) | The slug of the created provider specification, or null if scope configuration was not fetched |
| <a name="output_scope_configuration"></a> [scope\_configuration](#output\_scope\_configuration) | Parsed scope configuration from scope-configuration.json.tpl, or null if not fetched |
| <a name="output_scope_type_id"></a> [scope\_type\_id](#output\_scope\_type\_id) | ID of the scope type created from the template, or null with create\_scope\_type = false. |
| <a name="output_service_slug"></a> [service\_slug](#output\_service\_slug) | Slug (unique name) of the service specification created in nullplatform. |
| <a name="output_service_specification_id"></a> [service\_specification\_id](#output\_service\_specification\_id) | ID of the service specification created in nullplatform. |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "scope_definition",
  "description": "Provisions a nullplatform scope definition by fetching and rendering gomplate templates for service specifications, scope types, action specifications, and optional scope configurations, then creating the corresponding nullplatform resources",
  "architecture": "The module fetches JSON gomplate templates either from HTTP endpoints (data.http.service_spec_template, data.http.scope_type_template, data.http.action_templates, data.http.scope_configuration_template) or from local disk paths, then processes them through external shell programs (data.external.service_spec, data.external.scope_type, data.external.action_specs) using gomplate and jq. The rendered JSON drives creation of nullplatform_service_specification.from_template, nullplatform_scope_type.from_template, nullplatform_action_specification.from_templates (one per action), nullplatform_provider_specification.from_scope_configuration, and optionally nullplatform_package resources. A null_resource.nrn_patch with a local-exec provisioner calls the np CLI to write metrics and logging provider settings to the NRN when configure_nrn_settings is true.",
  "features": [
    "Creates nullplatform_service_specification from a gomplate-rendered service-spec.json.tpl fetched over HTTP or read from a local checkout",
    "Creates nullplatform_scope_type linked to the service specification using a rendered scope-type-definition.json.tpl template",
    "Creates one nullplatform_action_specification per action by rendering individual action template files resolved from the service spec or an explicit list",
    "Patches NRN settings with external metrics and logging provider names via the np CLI using a null_resource local-exec provisioner",
    "Creates nullplatform_provider_specification from an optional scope-configuration.json.tpl when create_scope_configuration is enabled",
    "Publishes a versioned nullplatform_package with artifact BOM entries supporting registration, lookup by identity, or explicit resource ID pinning",
    "Supports extra template environment variables passed to every gomplate render for installation-specific configuration"
  ],
  "inputs": [
    {
      "name": "nrn",
      "description": "Unique NRN identifier of the environment or resource in nullplatform",
      "required": true
    },
    {
      "name": "service_spec_slug",
      "description": "",
      "required": false
    },
    {
      "name": "template_env_vars",
      "description": "",
      "required": false
    },
    {
      "name": "package",
      "description": "",
      "required": false
    },
    {
      "name": "repository_service_spec",
      "description": "repository of service spec",
      "required": false
    },
    {
      "name": "repository_service_spec_branch",
      "description": "branch reference of service spec",
      "required": false
    },
    {
      "name": "repository_scope_template",
      "description": "repository of scope template",
      "required": false
    },
    {
      "name": "repository_scope_template_branch",
      "description": "branch reference of scope template",
      "required": false
    },
    {
      "name": "repository_action_templates",
      "description": "repository of action template",
      "required": false
    },
    {
      "name": "repository_action_templates_branch",
      "description": "branch reference of action template",
      "required": false
    },
    {
      "name": "local_specs_path",
      "description": "",
      "required": false
    },
    {
      "name": "service_path",
      "description": "Path within the repository where the service specification files are stored (e.g., 'services/api')",
      "required": false
    },
    {
      "name": "repo_path",
      "description": "Base path to the repository used as context for gomplate template rendering",
      "required": false
    },
    {
      "name": "action_spec_names",
      "description": "",
      "required": false
    },
    {
      "name": "service_spec_name",
      "description": "Name of the service that will be created from the specification template",
      "required": false
    },
    {
      "name": "service_spec_description",
      "description": "Description of the created service or associated scope type",
      "required": false
    },
    {
      "name": "np_api_key",
      "description": "Nullplatform API key used for executing local commands (e.g., 'np nrn patch'). Required with configure_nrn_settings.",
      "required": false
    },
    {
      "name": "external_metrics_provider",
      "description": "Name of the external metrics provider for monitoring integration",
      "required": false
    },
    {
      "name": "external_logging_provider",
      "description": "Name of the external log provider",
      "required": false
    },
    {
      "name": "create_scope_type",
      "description": "Create the scope type from scope-type-definition.json.tpl at nrn. Set to false when the specification is published as a package for other organizations: each one creates its own scope type when it installs the package, so the publisher's would only duplicate it.",
      "required": false
    },
    {
      "name": "configure_nrn_settings",
      "description": "Write the metrics and logs providers of the scope to the NRN settings at nrn (`np nrn patch`, needs `np` on the machine running the apply). Set to false when the specification is published as a package for other organizations: each one writes its own when it installs the package.",
      "required": false
    },
    {
      "name": "create_scope_configuration",
      "description": "Whether to fetch and apply scope-configuration.json.tpl from the template repo. Set to true only if the file exists for this scope.",
      "required": false
    },
    {
      "name": "scope_configuration_name_override",
      "description": "",
      "required": false
    },
    {
      "name": "extra_visible_to_nrns",
      "description": "",
      "required": false
    },
    {
      "name": "package_oci_default_registry",
      "description": "Default meta.registry for an oci_image package artifact whose own meta omits it. See var.package's artifacts docs.",
      "required": false
    },
    {
      "name": "package_oci_default_repository",
      "description": "Default meta.repository for an oci_image package artifact whose own meta omits it — the platform's own container-scope worker image. See var.package's artifacts docs.",
      "required": false
    }
  ],
  "outputs": [
    "service_specification_id",
    "service_slug",
    "scope_type_id",
    "actions_created",
    "scope_configuration",
    "provider_specification_id",
    "provider_specification_slug",
    "package_id",
    "package_published_revision_id",
    "package_default_version",
    "package_artifacts"
  ],
  "hash": "a2a77453945f2d6fdf55c0ea94e83f21"
}
END_AI_METADATA -->
