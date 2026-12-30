mock_provider "helm" {}
mock_provider "nullplatform" {}

variables {
  api_key                         = "test-api-key"
  tags_selectors                  = { dimension = "prod" }
  cloud_provider                  = "aws"
  aws_iam_role_arn                = "arn:aws:iam::123456789012:role/agent"
  cluster_name                    = "test-cluster"
  image_tag                       = "0.9.2"
  nullplatform_agent_helm_version = "5.2.0"
  agent_traffic_manager_tag       = "1.8.0"
  worker_orchestrator             = true
  worker_orchestrated_packages    = []
  admission_policy                = { create = true }
}

run "a_labeled_worker_renders_its_scope_and_gateway_namespaces" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{
      name               = "np-worker-containers"
      packages           = ["np-containers", "np-scheduled-task"]
      scope              = "labeled"
      gateway_namespaces = ["gateways"]
    }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].scope == "labeled"
    error_message = "the scope must reach the chart"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].gatewayNamespaces == ["gateways"]
    error_message = "gateway_namespaces must reach the chart"
  }
}

run "a_labeled_agent_without_workers" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_orchestrator     = false
    agent_repo              = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_scope              = "labeled"
    rbac_gateway_namespaces = ["gateways"]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "labeled" && yamldecode(helm_release.agent.values[0]).serviceAccount.gatewayNamespaces == ["gateways"]
    error_message = "the agent's scope and gateway namespaces must reach the chart"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy == { create = true }
    error_message = "the policy settings must be left to the chart"
  }
}

run "a_labeled_agent_whose_service_account_the_workers_share" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_orchestrated_packages = ["np-containers"]
    rbac_scope                   = "labeled"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "labeled" && yamldecode(helm_release.agent.values[0]).serviceAccount.role.executesScopes == true
    error_message = "workers on the agent's ServiceAccount use the agent's labeled scope"
  }
}

run "only_one_service_account_can_be_labeled" {
  command = plan

  variables {
    worker_service_accounts = [
      { name = "a", packages = ["np-containers"], scope = "labeled" },
      { name = "b", packages = ["np-scheduled-task"], scope = "labeled" },
    ]
  }

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]
}

run "labeled_needs_the_admission_policy" {
  command = plan

  variables {
    admission_policy        = {}
    worker_service_accounts = [{ name = "a", packages = ["np-containers"], scope = "labeled" }]
  }

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]
}

run "labeled_needs_a_chart_that_supports_it" {
  command = plan

  variables {
    nullplatform_agent_helm_version = "5.1.0"
    worker_service_accounts         = [{ name = "a", packages = ["np-containers"], scope = "labeled" }]
  }

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]
}

run "a_labeled_agent_must_run_scopes" {
  command = plan

  variables {
    rbac_scope = "labeled"
  }

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]
}

run "a_labeled_worker_needs_an_agent_without_cluster_wide_rules" {
  command = plan

  variables {
    worker_orchestrated_packages = ["postgres-db"]
    worker_service_accounts      = [{ name = "a", packages = ["np-containers"], scope = "labeled" }]
  }

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]
}

run "a_labeled_worker_next_to_an_agent_limited_to_namespaces" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_orchestrated_packages = ["postgres-db"]
    rbac_scope                   = "namespace"
    worker_service_accounts      = [{ name = "a", packages = ["np-containers"], scope = "labeled" }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "namespace"
    error_message = "the agent can keep its rules in its own namespaces"
  }
}

run "gateway_namespaces_need_the_labeled_scope" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "a", packages = ["np-containers"], gateway_namespaces = ["gateways"] }]
  }

  expect_failures = [terraform_data.cross_variable_validation]
}

run "labeled_warns_to_label_namespaces_at_plan" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
  }

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]
}

run "labeled_namespaces_ready_silences_the_warning" {
  command = plan

  variables {
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    labeled_namespaces_ready = true
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].scope == "labeled"
    error_message = "the labeled worker must still render"
  }
}

run "a_labeled_agent_next_to_a_worker_keeping_the_scopes_rules_is_refused" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]

  variables {
    agent_repo              = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_scope              = "labeled"
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"] }]
  }
}

run "a_labeled_agent_next_to_a_worker_with_its_own_rules_is_accepted" {
  command = plan

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    agent_repo = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_scope = "labeled"
    worker_service_accounts = [{
      name     = "np-worker-db"
      packages = ["postgres-db"]
      rules    = [{ apiGroups = ["apps"], resources = ["statefulsets"], verbs = ["get"] }]
    }]
  }
}

run "rbac_gateway_namespaces_need_rbac_scope_labeled" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    agent_repo              = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_gateway_namespaces = ["gateways"]
  }
}

run "a_labeled_worker_with_its_own_rules_is_refused" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{
      name     = "np-worker-containers"
      packages = ["np-containers"]
      scope    = "labeled"
      rules    = [{ apiGroups = ["apps"], resources = ["statefulsets"], verbs = ["get"] }]
    }]
  }
}

run "a_labeled_agent_with_its_own_rules_is_refused" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_orchestrator = false
    agent_repo          = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_scope          = "labeled"
    rbac_rules          = [{ apiGroups = ["apps"], resources = ["statefulsets"], verbs = ["get"] }]
  }
}

run "chart_versions_after_5_2_are_accepted" {
  command = plan

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts         = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    nullplatform_agent_helm_version = "v5.10.0"
  }
}

run "chart_6_is_accepted" {
  command = plan

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts         = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    nullplatform_agent_helm_version = "6.0.0"
  }
}

run "chart_5_1_is_refused" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready        = true
    worker_service_accounts         = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    nullplatform_agent_helm_version = "5.1.9"
  }
}
