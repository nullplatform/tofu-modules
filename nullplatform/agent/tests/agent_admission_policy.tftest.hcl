mock_provider "helm" {}
mock_provider "nullplatform" {}

variables {
  api_key                         = "test-api-key"
  tags_selectors                  = { dimension = "prod" }
  cloud_provider                  = "aws"
  aws_iam_role_arn                = "arn:aws:iam::123456789012:role/agent"
  cluster_name                    = "test-cluster"
  image_tag                       = "0.9.2"
  nullplatform_agent_helm_version = "5.1.0"
  agent_traffic_manager_tag       = "1.8.0"
}

run "admission_policy_is_off_by_default" {
  command = plan

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0])), "admissionPolicy")
    error_message = "with admission_policy unset nothing must be rendered, so charts without the policy keep working"
  }
}

run "admission_policy_off_renders_nothing" {
  command = plan

  variables {
    admission_policy = { create = false, reserved_namespaces = ["gateways"] }
  }

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0])), "admissionPolicy")
    error_message = "reserved_namespaces must not render while the policy is off"
  }
}

run "admission_policy_on_renders_create" {
  command = plan

  variables {
    admission_policy = { create = true }
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy == { create = true }
    error_message = "create = true must reach admissionPolicy.create and render no empty reservedNamespaces"
  }
}

run "admission_policy_reserved_namespaces_are_rendered" {
  command = plan

  variables {
    admission_policy = { create = true, reserved_namespaces = ["gateways", "istio-system"] }
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy.reservedNamespaces == ["gateways", "istio-system"]
    error_message = "reserved_namespaces must reach admissionPolicy.reservedNamespaces"
  }
}

run "admission_policy_with_workers_keeps_the_worker_values" {
  command = plan

  variables {
    worker_orchestrator = true
    admission_policy    = { create = true }
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy.create == true && contains(keys(yamldecode(helm_release.agent.values[0])), "worker")
    error_message = "the policy must render next to the worker values"
  }
}

run "admission_policy_rejects_invalid_reserved_namespaces" {
  command = plan

  variables {
    admission_policy = { create = true, reserved_namespaces = ["Not_A_Namespace"] }
  }

  expect_failures = [var.admission_policy]
}

run "admission_policy_allowed_writes_are_rendered_with_the_chart_keys" {
  command = plan

  variables {
    admission_policy = {
      create = true
      allowed_writes = [{
        namespaces = ["gateways"]
        api_groups = ["security.istio.io"]
        resources  = ["authorizationpolicies"]
        managed_by = ["http-route-access-control"]
      }]
    }
  }

  assert {
    condition = yamldecode(helm_release.agent.values[0]).admissionPolicy.allowedWrites == [{
      namespaces      = ["gateways"]
      apiGroups       = ["security.istio.io"]
      resources       = ["authorizationpolicies"]
      managedBy       = ["http-route-access-control"]
      serviceAccounts = []
    }]
    error_message = "allowed_writes must reach admissionPolicy.allowedWrites with the chart's camelCase keys"
  }
}

run "admission_policy_allowed_writes_not_rendered_while_off" {
  command = plan

  variables {
    admission_policy = {
      allowed_writes = [{
        namespaces = ["gateways"]
        api_groups = ["security.istio.io"]
        resources  = ["authorizationpolicies"]
        managed_by = ["http-route-access-control"]
      }]
    }
  }

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0])), "admissionPolicy")
    error_message = "allowed_writes must not render while the policy is off"
  }
}

run "admission_policy_allowed_writes_rejects_empty_fields" {
  command = plan

  variables {
    admission_policy = {
      create = true
      allowed_writes = [{
        namespaces = ["gateways"]
        api_groups = ["security.istio.io"]
        resources  = ["authorizationpolicies"]
        managed_by = []
      }]
    }
  }

  expect_failures = [var.admission_policy]
}

run "admission_policy_allowed_writes_rejects_wildcards" {
  command = plan

  variables {
    admission_policy = {
      create = true
      allowed_writes = [{
        namespaces = ["gateways"]
        api_groups = ["*"]
        resources  = ["authorizationpolicies"]
        managed_by = ["http-route-access-control"]
      }]
    }
  }

  expect_failures = [var.admission_policy]
}

run "admission_policy_rejects_older_chart" {
  command = plan

  variables {
    nullplatform_agent_helm_version = "5.0.0"
    admission_policy                = { create = true }
  }

  expect_failures = [var.admission_policy]
}

run "admission_policy_off_accepts_older_chart" {
  command = plan

  variables {
    nullplatform_agent_helm_version = "5.0.0"
    admission_policy                = { create = false }
  }

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0])), "admissionPolicy")
    error_message = "with the policy off the chart version must not be checked and nothing must be rendered"
  }
}

run "admission_policy_accepts_newer_major" {
  command = plan

  variables {
    nullplatform_agent_helm_version = "6.0.0"
    admission_policy                = { create = true }
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy.create == true
    error_message = "a later major chart version must be accepted"
  }
}

run "admission_policy_accepts_v_prefix" {
  command = plan

  variables {
    nullplatform_agent_helm_version = "v5.1.0"
    admission_policy                = { create = true }
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy.create == true
    error_message = "a version with a v prefix must be accepted"
  }
}
