mock_provider "helm" {}
mock_provider "nullplatform" {}

variables {
  api_key                         = "test-api-key"
  tags_selectors                  = { dimension = "prod" }
  cloud_provider                  = "aws"
  aws_iam_role_arn                = "arn:aws:iam::123456789012:role/agent"
  cluster_name                    = "test-cluster"
  image_tag                       = "0.9.2"
  nullplatform_agent_helm_version = "5.0.0"
  agent_traffic_manager_tag       = "1.8.0"
  worker_orchestrator             = true
}

run "agent_executes_scopes_while_workers_share_its_service_account" {
  command = plan

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.role.executesScopes == true
    error_message = "workers in worker_orchestrated_packages run as the agent's ServiceAccount, so the agent must keep the scopes rules"
  }
}

run "agent_only_orchestrates_when_no_worker_shares_its_service_account" {
  command = plan

  variables {
    worker_orchestrated_packages = []
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.role.executesScopes == false
    error_message = "with no agent_repo and no worker on its ServiceAccount the agent does not run scopes"
  }
}

run "agent_executes_scopes_with_agent_repo_and_orchestration_off" {
  command = plan

  variables {
    worker_orchestrator = false
    agent_repo          = ["https://github.com/nullplatform/scopes.git#v1.20.0"]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.role.executesScopes == true
    error_message = "the legacy exec flow runs scopes inside the agent"
  }
}

run "agent_scope_is_left_to_the_chart_by_default" {
  command = plan

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0]).serviceAccount), "scope") && !contains(keys(yamldecode(helm_release.agent.values[0]).serviceAccount), "additionalNamespaces") && !contains(keys(yamldecode(helm_release.agent.values[0]).serviceAccount.role), "rules")
    error_message = "unset RBAC inputs must render nothing so the chart picks its defaults"
  }
}

run "agent_scope_namespaces_and_rules_are_rendered" {
  command = plan

  variables {
    rbac_scope                 = "namespace"
    rbac_additional_namespaces = ["nullplatform", "gateways"]
    rbac_rules = [
      { apiGroups = [""], resources = ["pods"], verbs = ["get", "list"] },
      { apiGroups = [""], resources = ["namespaces"], verbs = ["get"], resourceNames = ["nullplatform"] },
    ]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "namespace"
    error_message = "rbac_scope must reach serviceAccount.scope"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.additionalNamespaces == ["nullplatform", "gateways"]
    error_message = "rbac_additional_namespaces must reach serviceAccount.additionalNamespaces"
  }

  assert {
    condition = jsonencode(yamldecode(helm_release.agent.values[0]).serviceAccount.role.rules) == jsonencode([
      { apiGroups = [""], resources = ["pods"], verbs = ["get", "list"] },
      { apiGroups = [""], resourceNames = ["nullplatform"], resources = ["namespaces"], verbs = ["get"] },
    ])
    error_message = "rbac_rules must render as given, without null resourceNames"
  }
}

run "agent_scope_rejects_unknown_values" {
  command = plan

  variables {
    rbac_scope = "cluster-wide"
  }

  expect_failures = [var.rbac_scope]
}

run "worker_service_accounts_carry_their_cloud_identity_and_rbac" {
  command = plan

  variables {
    worker_orchestrated_packages = []
    worker_service_accounts = [
      {
        name                  = "np-worker-containers"
        packages              = ["containers", "scheduled-task"]
        aws_iam_role_arn      = "arn:aws:iam::123456789012:role/np-worker-containers"
        scope                 = "namespace"
        additional_namespaces = ["nullplatform"]
      },
      {
        name            = "np-worker-azure"
        packages        = ["azure-pkg"]
        azure_client_id = "00000000-0000-0000-0000-000000000000"
        annotations     = { team = "platform" }
        rules           = [{ apiGroups = [""], resources = ["configmaps"], verbs = ["get"] }]
      },
    ]
  }

  assert {
    condition = jsonencode(yamldecode(helm_release.agent.values[0]).worker.serviceAccounts) == jsonencode([
      {
        additionalNamespaces = ["nullplatform"]
        annotations          = { "eks.amazonaws.com/role-arn" = "arn:aws:iam::123456789012:role/np-worker-containers" }
        name                 = "np-worker-containers"
        packages             = ["containers", "scheduled-task"]
        scope                = "namespace"
      },
      {
        annotations = { "azure.workload.identity/client-id" = "00000000-0000-0000-0000-000000000000", team = "platform" }
        name        = "np-worker-azure"
        packages    = ["azure-pkg"]
        podLabels   = { "azure.workload.identity/use" = "true" }
        rules       = [{ apiGroups = [""], resources = ["configmaps"], verbs = ["get"] }]
        scope       = "cluster"
      },
    ])
    error_message = "each worker ServiceAccount must carry its identity annotations, pod labels, scope and rules"
  }
}

run "worker_service_accounts_are_empty_by_default" {
  command = plan

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts == []
    error_message = "no worker ServiceAccount is created unless declared"
  }
}

run "worker_service_accounts_need_worker_orchestration" {
  command = plan

  variables {
    worker_orchestrator          = false
    worker_orchestrated_packages = []
    worker_service_accounts      = [{ name = "np-worker", packages = ["containers"] }]
  }

  expect_failures = [terraform_data.cross_variable_validation]
}

run "a_package_cannot_share_the_agent_service_account_and_have_its_own" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "np-worker", packages = ["containers"] }]
  }

  expect_failures = [terraform_data.cross_variable_validation]
}

run "a_package_belongs_to_one_worker_service_account" {
  command = plan

  variables {
    worker_orchestrated_packages = []
    worker_service_accounts = [
      { name = "a", packages = ["containers"] },
      { name = "b", packages = ["containers"] },
    ]
  }

  expect_failures = [var.worker_service_accounts]
}

run "worker_service_account_scope_rejects_unknown_values" {
  command = plan

  variables {
    worker_orchestrated_packages = []
    worker_service_accounts      = [{ name = "a", packages = ["containers"], scope = "all" }]
  }

  expect_failures = [var.worker_service_accounts]
}

run "outputs_report_the_role_and_access_level_the_chart_gets" {
  command = plan

  variables {
    worker_orchestrated_packages = []
  }

  assert {
    condition     = output.executes_scopes == false && output.rbac_scope == "namespace"
    error_message = "an agent that only orchestrates workers gets namespace RBAC"
  }

  assert {
    condition     = output.service_account_name == "nullplatform-agent" && output.namespace == "nullplatform-tools" && output.tags == "dimension:prod"
    error_message = "identity outputs must mirror the release"
  }
}

run "outputs_report_cluster_access_when_the_agent_runs_scopes" {
  command = plan

  assert {
    condition     = output.executes_scopes == true && output.rbac_scope == "cluster"
    error_message = "an agent that runs scopes gets cluster RBAC unless rbac_scope says otherwise"
  }
}

run "outputs_report_an_explicit_rbac_scope" {
  command = plan

  variables {
    rbac_scope = "namespace"
  }

  assert {
    condition     = output.rbac_scope == "namespace"
    error_message = "an explicit rbac_scope wins"
  }
}
