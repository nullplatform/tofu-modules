# Action templates under specs/links/<link>/actions/ become action
# specifications of that link, pinned in the package under the link.

# Known ids at plan, so the package's components can be compared whole. The
# link already owns one default action, as with use_default_actions.
mock_provider "nullplatform" {
  mock_resource "nullplatform_service_specification" {
    defaults = {
      id                    = "service-spec-id"
      last_snapshot_id      = "service-spec-snap"
      action_specifications = []
    }
  }

  mock_resource "nullplatform_link_specification" {
    defaults = {
      id               = "link-spec-id"
      last_snapshot_id = "link-spec-snap"
      action_specifications = [
        { id = "default-action-id", name = "Create connect", slug = "create-connect", last_snapshot_id = "default-action-snap" },
      ]
    }
  }

  mock_resource "nullplatform_action_specification" {
    defaults = {
      id               = "link-action-id"
      last_snapshot_id = "link-action-snap"
    }
  }
}

mock_provider "http" {}

variables {
  nrn               = "organization=1:account=2"
  git_provider      = "local"
  local_specs_path  = "./tests/fixtures/svc"
  service_path      = "svc"
  service_name      = "Example"
  repository_branch = "v1.0.0"
  available_links   = ["connect"]
  package           = { version = "1.0.0" }
}

# Without available_link_actions the package pins exactly what it pinned
# before: the service, the link's default actions and the link.
run "without_link_actions_the_package_is_unchanged" {
  command = plan

  assert {
    condition     = length(nullplatform_action_specification.link_from_templates) == 0
    error_message = "No link action specification should be created by default"
  }

  assert {
    condition = jsonencode([
      for c in nullplatform_package.this[0].components : [c.name, c.resource_type, c.resource_id, c.resource_revision_id, c.parent_id]
      ]) == jsonencode([
      ["service", "service_specification", "service-spec-id", "service-spec-snap", null],
      ["connect/create-connect", "action_specification", "default-action-id", "default-action-snap", "link-spec-id"],
      ["connect", "link_specification", "link-spec-id", "link-spec-snap", "service-spec-id"],
    ])
    error_message = "The package components must not change when no link action is given"
  }
}

run "a_link_action_is_created_on_its_link_from_its_template" {
  command = plan

  variables {
    available_link_actions = { connect = ["list-items"] }
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].link_specification_id == "link-spec-id"
    error_message = "The action specification must belong to its link"
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].service_specification_id == null
    error_message = "A link action specification must not belong to the service specification"
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].name == "List items"
    error_message = "The name must come from the template"
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].parallelize == true
    error_message = "parallelize must come from the template"
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].retryable == false
    error_message = "retryable must come from the template"
  }
}

run "a_link_action_is_pinned_under_its_link" {
  command = plan

  variables {
    available_link_actions = { connect = ["list-items"] }
  }

  assert {
    condition = jsonencode([
      for c in nullplatform_package.this[0].components : [c.name, c.resource_type, c.resource_id, c.resource_revision_id, c.parent_id]
      ]) == jsonencode([
      ["service", "service_specification", "service-spec-id", "service-spec-snap", null],
      ["connect/create-connect", "action_specification", "default-action-id", "default-action-snap", "link-spec-id"],
      ["connect/list-items", "action_specification", "link-action-id", "link-action-snap", "link-spec-id"],
      ["connect", "link_specification", "link-spec-id", "link-spec-snap", "service-spec-id"],
    ])
    error_message = "The link action must be pinned as <link>/<template name>, parented to its link"
  }
}

# A link lists every action it owns, the templated ones too: from the release
# after the one that creates it, the link action reaches the package through
# the link as well, and must still be pinned once.
run "a_link_action_listed_by_its_link_is_pinned_once" {
  command = plan

  variables {
    available_link_actions = { connect = ["list-items"] }
  }

  override_resource {
    target = nullplatform_link_specification.from_templates
    values = {
      id               = "link-spec-id"
      last_snapshot_id = "link-spec-snap"
      action_specifications = [
        { id = "default-action-id", name = "Create connect", slug = "create-connect", last_snapshot_id = "default-action-snap" },
        { id = "link-action-id", name = "List items", slug = "list-items", last_snapshot_id = "link-action-snap" },
      ]
    }
  }

  assert {
    condition = jsonencode([
      for c in nullplatform_package.this[0].components : c.name
    ]) == jsonencode(["service", "connect/create-connect", "connect/list-items", "connect"])
    error_message = "A link action must be pinned once, as an explicit action, not again as a default one"
  }
}

run "a_link_action_of_a_link_not_published_is_refused" {
  command = plan

  variables {
    available_link_actions = { other = ["list-items"] }
  }

  expect_failures = [var.available_link_actions]
}

# From a repository, a link action template is fetched next to its link's.
override_data {
  target = data.http.service_spec_template
  values = {
    status_code   = 200
    response_body = <<-EOT
      {"type": "dependency", "use_default_actions": true, "attributes": {"schema": {}, "values": {}}, "selectors": {"category": "Any", "imported": false, "provider": "Any", "sub_category": "Any"}}
    EOT
  }
}

override_data {
  target = data.http.link_templates
  values = {
    status_code   = 200
    response_body = <<-EOT
      {"name": "Connect", "attributes": {"schema": {}, "values": {}}}
    EOT
  }
}

override_data {
  target = data.http.link_action_templates
  values = {
    status_code   = 200
    response_body = <<-EOT
      {"name": "List items", "type": "custom", "parallelize": true, "parameters": {"schema": {}, "values": {}}, "results": {"schema": {}, "values": {}}}
    EOT
  }
}

run "a_link_action_template_is_fetched_from_github" {
  command = plan

  variables {
    git_provider           = "github"
    local_specs_path       = null
    repository_org         = "example-org"
    repository_name        = "example-repo"
    available_link_actions = { connect = ["list-items"] }
  }

  assert {
    condition     = data.http.link_action_templates["connect/list-items"].url == "https://raw.githubusercontent.com/example-org/example-repo/refs/tags/v1.0.0/svc/specs/links/connect/actions/list-items.json.tpl"
    error_message = "The template must be fetched from specs/links/<link>/actions/<name>.json.tpl"
  }

  assert {
    condition     = nullplatform_action_specification.link_from_templates["connect/list-items"].name == "List items"
    error_message = "The fetched template must reach the action specification"
  }
}

run "a_link_action_template_is_fetched_from_gitlab" {
  command = plan

  variables {
    git_provider           = "gitlab"
    local_specs_path       = null
    repository_org         = "example-org"
    repository_name        = "example-repo"
    available_link_actions = { connect = ["list-items"] }
  }

  assert {
    condition     = data.http.link_action_templates["connect/list-items"].url == "https://gitlab.com/api/v4/projects/example-org%2Fexample-repo/repository/files/svc%2Fspecs%2Flinks%2Fconnect%2Factions%2Flist-items.json.tpl/raw?ref=v1.0.0"
    error_message = "The template path must be URL-encoded for the GitLab files API"
  }
}

run "a_link_action_template_is_fetched_from_bitbucket" {
  command = plan

  variables {
    git_provider           = "bitbucket"
    local_specs_path       = null
    repository_org         = "example-org"
    repository_name        = "example-repo"
    available_link_actions = { connect = ["list-items"] }
  }

  assert {
    condition     = data.http.link_action_templates["connect/list-items"].url == "https://bitbucket.org/example-org/example-repo/raw/v1.0.0/svc/specs/links/connect/actions/list-items.json.tpl"
    error_message = "The template must be fetched from the Bitbucket raw endpoint"
  }
}
