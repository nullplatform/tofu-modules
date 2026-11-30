mock_provider "nullplatform" {}

variables {
  nrn            = "organization=1:account=2"
  tags_selectors = { environment = "test" }
}

run "no_filters_by_default" {
  command = plan

  assert {
    condition     = nullplatform_notification_channel.from_template.filters == null
    error_message = "Without filters the channel must receive every parameter event of the NRN."
  }
}

run "empty_filters_mean_no_filter" {
  command = plan

  variables {
    filters = {}
  }

  assert {
    condition     = nullplatform_notification_channel.from_template.filters == null
    error_message = "An empty filter must behave as no filter (null, not \"{}\")."
  }
}

run "filters_are_json_encoded" {
  command = plan

  variables {
    filters = { "provider.attributes.setup.address" = "https://vault.example.com" }
  }

  assert {
    condition     = jsondecode(nullplatform_notification_channel.from_template.filters) == { "provider.attributes.setup.address" = "https://vault.example.com" }
    error_message = "filters must reach the channel as the JSON of the expression."
  }
}

run "filters_with_logical_operators_pass_through" {
  command = plan

  variables {
    filters = {
      "$or" = [
        { "provider.attributes.setup.address" = "https://a.example.com" },
        { "provider.attributes.setup.address" = "https://b.example.com" },
      ]
    }
  }

  assert {
    condition = jsondecode(nullplatform_notification_channel.from_template.filters) == {
      "$or" = [
        { "provider.attributes.setup.address" = "https://a.example.com" },
        { "provider.attributes.setup.address" = "https://b.example.com" },
      ]
    }
    error_message = "filters with logical operators must be passed through unchanged."
  }
}

run "filters_apply_to_package_exec_channel" {
  command = plan

  variables {
    worker_orchestrator = true
    filters             = { "provider.attributes.setup.address" = "https://vault.example.com" }
  }

  assert {
    condition     = jsondecode(nullplatform_notification_channel.from_template.filters)["provider.attributes.setup.address"] == "https://vault.example.com"
    error_message = "filters must be set on the package-exec channel too."
  }

  assert {
    condition     = nullplatform_notification_channel.from_template.configuration[0].agent[0].command[0].type == "package-exec"
    error_message = "Setting filters must not change the command type."
  }
}

run "filters_reject_json_string" {
  command = plan

  variables {
    filters = "{\"provider.attributes.setup.address\":\"https://vault.example.com\"}"
  }

  expect_failures = [var.filters]
}
