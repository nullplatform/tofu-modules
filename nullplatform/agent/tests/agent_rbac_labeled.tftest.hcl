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

run "a_labeled_worker_renders_its_scope_and_namespace_roles" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{
      name     = "np-worker-containers"
      packages = ["np-containers", "np-scheduled-task"]
      scope    = "labeled"
      namespace_roles = [
        { namespaces = ["gateways"] },
        { namespaces = ["kube-system"], rules = [{ apiGroups = [""], resources = ["pods"], verbs = ["list"] }] },
      ]
    }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].scope == "labeled"
    error_message = "the scope must reach the chart"
  }

  assert {
    condition = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].namespaceRoles == [
      { namespaces = ["gateways"] },
      { namespaces = ["kube-system"], rules = [{ apiGroups = [""], resources = ["pods"], verbs = ["list"] }] },
    ]
    error_message = "namespace_roles must reach the chart, without rules when it uses the defaults and without null fields"
  }
}

run "a_labeled_agent_without_workers" {
  command = plan

  # The plan warns to label namespaces
  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_orchestrator  = false
    agent_repo           = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_scope           = "labeled"
    rbac_namespace_roles = [{ namespaces = ["gateways"] }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "labeled" && yamldecode(helm_release.agent.values[0]).serviceAccount.namespaceRoles == [{ namespaces = ["gateways"] }]
    error_message = "the agent's scope and namespace roles must reach the chart"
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

run "namespace_roles_need_the_labeled_scope" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "a", packages = ["np-containers"], namespace_roles = [{ namespaces = ["gateways"] }] }]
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

run "the_deploy_lock_cannot_be_in_a_reserved_namespace" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation, check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    workload_namespace      = "nullplatform-tools"
  }
}

run "rbac_namespace_roles_need_rbac_scope_labeled" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    agent_repo           = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
    rbac_namespace_roles = [{ namespaces = ["gateways"] }]
  }
}

run "namespace_roles_need_namespaces" {
  command = plan

  expect_failures = [var.rbac_namespace_roles, var.worker_service_accounts]

  variables {
    rbac_namespace_roles    = [{ namespaces = [] }]
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled", namespace_roles = [{ namespaces = [] }] }]
  }
}

# The chart reads the deploy lock namespace from every env source; each one
# that names a reserved namespace is refused at plan time.
run "the_deploy_lock_from_extra_envs_cannot_be_reserved" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    extra_envs               = { NP_DEPLOY_LOCK_NAMESPACE = "default" }
  }
}

run "the_deploy_lock_from_extra_envs_cannot_be_a_kube_namespace" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    extra_envs               = { K8S_NAMESPACE = "kube-system" }
  }
}

run "the_deploy_lock_cannot_be_in_a_listed_reserved_namespace" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    admission_policy         = { create = true, reserved_namespaces = ["nullplatform"] }
  }
}

run "the_deploy_lock_cannot_be_in_the_worker_namespace" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    worker                   = { namespace = "nullplatform" }
  }
}

run "the_deploy_lock_from_a_worker_patch_cannot_be_reserved" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    worker = {
      patches = [{ target = { package = "np-containers" }, merge = { spec = { containers = [{ name = "worker", env = [{ name = "K8S_NAMESPACE", value = "default" }] }] } } }]
    }
  }
}

run "the_deploy_lock_cannot_be_in_a_namespace_roles_namespace" {
  command = plan

  expect_failures = [terraform_data.cross_variable_validation]

  variables {
    labeled_namespaces_ready = true
    worker_service_accounts  = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled", namespace_roles = [{ namespaces = ["shared-gw"] }] }]
    workload_namespace       = "shared-gw"
  }
}

run "the_deploy_lock_in_a_labeled_namespace_is_accepted_and_policy_settings_reach_the_chart" {
  command = plan

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
    extra_envs              = { NP_DEPLOY_LOCK_NAMESPACE = "apps" }
    admission_policy = {
      create                = true
      tools_namespace       = "np-tools"
      namespace_labels      = ["team"]
      namespace_annotations = ["owner"]
    }
  }

  assert {
    condition = yamldecode(helm_release.agent.values[0]).admissionPolicy == {
      create               = true
      toolsNamespace       = "np-tools"
      namespaceLabels      = ["team"]
      namespaceAnnotations = ["owner"]
    }
    error_message = "tools_namespace, namespace_labels and namespace_annotations must reach the chart"
  }
}

run "the_default_policy_settings_are_left_to_the_chart" {
  command = plan

  expect_failures = [check.labeled_scope_needs_labeled_namespaces]

  variables {
    worker_service_accounts = [{ name = "np-worker-containers", packages = ["np-containers"], scope = "labeled" }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).admissionPolicy == { create = true }
    error_message = "unset policy settings must not be rendered"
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
