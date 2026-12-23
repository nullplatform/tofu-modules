mock_provider "nullplatform" {}

override_data {
  target = data.nullplatform_package.this
  values = {
    id = "dummy-package-id"
  }
}

variables {
  nrn          = "organization=1:account=2:namespace=3"
  package_slug = "dummy-package"
}

run "configures_the_package_visible_at_the_place" {
  command = plan

  assert {
    condition     = data.nullplatform_package.this.visible_at == "organization=1:account=2:namespace=3" && data.nullplatform_package.this.slug == "dummy-package"
    error_message = "The package must be looked up as visible at the place's nrn"
  }

  assert {
    condition     = nullplatform_package_configuration.this.package_id == "dummy-package-id" && nullplatform_package_configuration.this.nrn == "organization=1:account=2:namespace=3"
    error_message = "The place must be configured for the package found, at nrn"
  }
}

# With nothing else given the place is everything under nrn, with no values,
# and none of the optional arguments is sent.
run "a_place_with_only_an_nrn_sends_nothing_else" {
  command = plan

  assert {
    condition     = length(nullplatform_package_configuration.this.dimensions) == 0
    error_message = "With no dimensions the place must be everything under nrn"
  }

  assert {
    condition     = nullplatform_package_configuration.this.values == null && nullplatform_package_configuration.this.imports == null && nullplatform_package_configuration.this.no_hooks == null
    error_message = "With no values, no imports and hooks left on, none of the three must be sent"
  }
}

run "dimensions_and_values_reach_the_place" {
  command = plan

  variables {
    dimensions = { environment = "production" }
    values = {
      settings = { size = "large", replicas = 3 }
      channel  = { selector = { cluster = "production" } }
    }
  }

  assert {
    condition     = nullplatform_package_configuration.this.dimensions == tomap({ environment = "production" })
    error_message = "dimensions must reach the place unchanged"
  }

  assert {
    condition     = jsondecode(nullplatform_package_configuration.this.values) == { settings = { size = "large", replicas = 3 }, channel = { selector = { cluster = "production" } } }
    error_message = "values must reach the place as the JSON of what was given, groups and all"
  }
}

run "the_installed_version_imports_and_no_hooks_reach_the_place" {
  command = plan

  variables {
    package_version = "1.2.3"
    imports         = { channel = "dummy-channel-id" }
    no_hooks        = true
  }

  assert {
    condition     = nullplatform_package_configuration.this.version == "1.2.3"
    error_message = "package_version must reach the place, so a move of the installation configures it again"
  }

  assert {
    condition     = nullplatform_package_configuration.this.imports == tomap({ channel = "dummy-channel-id" })
    error_message = "imports must reach the place unchanged"
  }

  assert {
    condition     = nullplatform_package_configuration.this.no_hooks == true
    error_message = "no_hooks must reach the place"
  }
}

run "what_configuring_made_is_reported" {
  command = apply

  variables {
    dimensions = { environment = "production" }
  }

  override_resource {
    target = nullplatform_package_configuration.this
    values = {
      id              = "dummy-configuration-id"
      installation_id = "dummy-installation-id"
      version         = "1.2.3"
      status          = "active"
      message         = ""
      resources = [
        { name = "settings", resource_type = "provider", id = "dummy-provider", ref = "provider/settings", origin = "created", version = "1.2.3" },
      ]
      outputs = { bucket = "dummy-bucket" }
    }
  }

  assert {
    condition     = output.configuration_id == "dummy-configuration-id" && output.installation_id == "dummy-installation-id"
    error_message = "The place's id and its installation's must be reported"
  }

  assert {
    condition     = output.nrn == "organization=1:account=2:namespace=3" && output.dimensions == tomap({ environment = "production" })
    error_message = "The place must be reported as it was given"
  }

  assert {
    condition     = output.status == "active" && output.message == "" && output.version == "1.2.3"
    error_message = "status, message and version must be the place's"
  }

  assert {
    condition     = output.resources[0].ref == "provider/settings" && output.outputs["bucket"] == "dummy-bucket"
    error_message = "resources and outputs must report what configuring made and what its tasks answered"
  }
}
