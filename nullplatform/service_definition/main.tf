resource "nullplatform_service_specification" "from_template" {
  name                = var.service_name
  slug                = var.service_slug # null: derived from the name by the platform
  visible_to          = local.visible_to_nrns
  type                = local.service_spec_parsed.type
  attributes          = jsonencode(local.service_spec_parsed.attributes)
  use_default_actions = local.service_spec_parsed.use_default_actions

  selectors {
    category     = local.service_spec_parsed.selectors.category
    imported     = local.service_spec_parsed.selectors.imported
    provider     = local.service_spec_parsed.selectors.provider
    sub_category = local.service_spec_parsed.selectors.sub_category
  }
  dimensions = jsonencode(local.effective_dimensions)
}

resource "nullplatform_action_specification" "from_templates" {
  for_each   = toset(local.available_actions)
  depends_on = [nullplatform_service_specification.from_template]

  service_specification_id = local.service_specification_id
  name                     = local.action_specs_parsed[each.key].name
  type                     = local.action_specs_parsed[each.key].type
  parameters               = jsonencode(local.action_specs_parsed[each.key].parameters)
  results                  = jsonencode(local.action_specs_parsed[each.key].results)
  retryable                = try(local.action_specs_parsed[each.key].retryable, false)
  annotations              = try(jsonencode(local.action_specs_parsed[each.key].annotations), null)
  icon                     = try(local.action_specs_parsed[each.key].icon, null)
  external                 = try(jsonencode(local.action_specs_parsed[each.key].external), null)
}

resource "nullplatform_link_specification" "from_templates" {
  for_each   = toset(local.available_links)
  depends_on = [nullplatform_service_specification.from_template]

  name                = local.link_specs_parsed[each.key].name
  slug                = lookup(var.link_slugs, each.key, null) # null: derived from the template's name
  unique              = try(local.link_specs_parsed[each.key].unique, false)
  specification_id    = local.service_specification_id
  attributes          = jsonencode(local.link_specs_parsed[each.key].attributes)
  use_default_actions = try(local.link_specs_parsed[each.key].use_default_actions, true)

  assignable_to = try(local.link_specs_parsed[each.key].assignable_to, "any")
  scopes        = jsonencode(try(local.link_specs_parsed[each.key].scopes, {}))
  dimensions    = jsonencode(try(local.link_specs_parsed[each.key].dimensions, {}))
  external      = try(jsonencode(local.link_specs_parsed[each.key].external), null)

  selectors {
    category     = local.service_spec_parsed.selectors.category
    imported     = local.service_spec_parsed.selectors.imported
    provider     = local.service_spec_parsed.selectors.provider
    sub_category = local.service_spec_parsed.selectors.sub_category
  }
}

# Action specifications of a link, from specs/links/<link>/actions/ templates.
resource "nullplatform_action_specification" "link_from_templates" {
  for_each = local.link_actions

  link_specification_id = nullplatform_link_specification.from_templates[each.value.link].id
  name                  = local.link_action_specs_parsed[each.key].name
  type                  = local.link_action_specs_parsed[each.key].type
  parameters            = jsonencode(local.link_action_specs_parsed[each.key].parameters)
  results               = jsonencode(local.link_action_specs_parsed[each.key].results)
  retryable             = try(local.link_action_specs_parsed[each.key].retryable, false)
  parallelize           = try(local.link_action_specs_parsed[each.key].parallelize, false)
  annotations           = try(jsonencode(local.link_action_specs_parsed[each.key].annotations), null)
  icon                  = try(local.link_action_specs_parsed[each.key].icon, null)
  external              = try(jsonencode(local.link_action_specs_parsed[each.key].external), null)
}
