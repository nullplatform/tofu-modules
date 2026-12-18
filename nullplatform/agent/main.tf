################################################################################
# Nullplatform agent Helm release
################################################################################

resource "terraform_data" "api_key_trigger" {
  input = var.api_key
}

resource "terraform_data" "cross_variable_validation" {
  lifecycle {
    precondition {
      condition     = var.cloud_provider != "aws" || var.aws_iam_role_arn != ""
      error_message = "aws_iam_role_arn is required when cloud_provider is 'aws'."
    }
    precondition {
      condition     = var.cloud_provider != "aws" || var.cluster_name != "" || lookup(var.extra_envs, "CLUSTER_NAME", "") != ""
      error_message = "cluster_name is required when cloud_provider is 'aws': the k8s scope needs it to find the EKS OIDC provider when it creates IAM roles. Set cluster_name (extra_envs.CLUSTER_NAME is still accepted for existing installations)."
    }
    precondition {
      condition     = var.shutdown_drain_timeout_seconds == null || var.termination_grace_period_seconds == null || try(var.shutdown_drain_timeout_seconds + 10 <= var.termination_grace_period_seconds, false)
      error_message = "shutdown_drain_timeout_seconds must be at least 10s below termination_grace_period_seconds: the agent is killed when the grace period runs out, cutting the drain and the disconnect after it."
    }
    precondition {
      condition     = !var.topology_spread_constraints_enabled || coalesce(var.replicas, 1) > 1
      error_message = "topology_spread_constraints_enabled needs more than one agent replica: raise replicas, or disable topology spread."
    }
    precondition {
      condition     = var.topology_spread_constraints_enabled || length(var.topology_spread_constraints) == 0
      error_message = "topology_spread_constraints is set but topology_spread_constraints_enabled is false, so nothing would apply them: enable it or drop the constraints."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.azure_workload_identity || (var.azure_client_id != null && var.azure_client_secret != null)
      error_message = "On 'azure', set azure_workload_identity = true or provide both azure_client_id and azure_client_secret."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.azure_client_secret == null || var.azure_client_id != null
      error_message = "azure_client_secret is set without azure_client_id."
    }
    precondition {
      condition     = !(var.cloud_provider == "azure" && var.azure_workload_identity) || var.service_account_name != ""
      error_message = "azure_workload_identity needs service_account_name: worker pods must run as the federated ServiceAccount."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.azure_subscription_id != null
      error_message = "azure_subscription_id is required when cloud_provider is 'azure'."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.azure_resource_group != null
      error_message = "azure_resource_group is required when cloud_provider is 'azure'."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.private_hosted_zone_rg != null
      error_message = "private_hosted_zone_rg is required when cloud_provider is 'azure'."
    }
    precondition {
      condition     = var.cloud_provider != "azure" || var.azure_tenant_id != null
      error_message = "azure_tenant_id is required when cloud_provider is 'azure'."
    }
    precondition {
      condition     = length(var.worker_service_accounts) == 0 || var.worker_orchestrator
      error_message = "worker_service_accounts needs worker_orchestrator = true: without workers no pod runs with those ServiceAccounts."
    }
    precondition {
      condition     = length(setintersection(toset(var.worker_orchestrated_packages), toset(flatten([for sa in var.worker_service_accounts : sa.packages])))) == 0
      error_message = "A package cannot be in worker_orchestrated_packages and in worker_service_accounts: remove it from worker_orchestrated_packages to run it with its own ServiceAccount."
    }
    precondition {
      condition     = length(local.labeled_service_accounts) <= 1
      error_message = "Only one ServiceAccount can have scope \"labeled\", and it is set on ${join(", ", local.labeled_service_accounts)}. Run every package that creates namespaces with the same one."
    }
    precondition {
      condition     = length(local.labeled_service_accounts) == 0 || var.admission_policy.create
      error_message = "scope \"labeled\" needs admission_policy.create = true: RBAC cannot limit where a ServiceAccount creates RoleBindings, the admission policy does."
    }
    precondition {
      # Earlier charts do not know the scope.
      condition = length(local.labeled_service_accounts) == 0 || try(
        tonumber(regex("^v?(\\d+)\\.(\\d+)\\.", var.nullplatform_agent_helm_version)[0]) > 5 ||
        (tonumber(regex("^v?(\\d+)\\.(\\d+)\\.", var.nullplatform_agent_helm_version)[0]) == 5 &&
        tonumber(regex("^v?(\\d+)\\.(\\d+)\\.", var.nullplatform_agent_helm_version)[1]) >= 2),
        false
      )
      error_message = "scope \"labeled\" needs nullplatform_agent_helm_version 5.2.0 or later."
    }
    precondition {
      condition     = var.rbac_scope != "labeled" || local.executes_scopes || length(var.rbac_rules) > 0
      error_message = "rbac_scope \"labeled\" has nothing to grant: the agent does not run scopes. Set scope = \"labeled\" on the worker_service_accounts entry that runs them."
    }
    precondition {
      condition     = length([for sa in var.worker_service_accounts : sa if sa.scope == "labeled"]) == 0 || !local.executes_scopes || coalesce(var.rbac_scope, "cluster") != "cluster"
      error_message = "A worker has scope \"labeled\" but the agent still runs scopes with cluster-wide rules. Empty worker_orchestrated_packages and agent_repo, or set rbac_scope = \"namespace\"."
    }
    precondition {
      condition     = var.rbac_scope != "labeled" || length([for sa in var.worker_service_accounts : sa.name if sa.scope != "labeled" && length(sa.rules) == 0]) == 0
      error_message = "rbac_scope \"labeled\" has no effect while worker_service_accounts ${join(", ", [for sa in var.worker_service_accounts : sa.name if sa.scope != "labeled" && length(sa.rules) == 0])} keep the scopes rules (empty rules). Remove those entries so their packages run with the agent's ServiceAccount, or set scope = \"labeled\" on the entry instead of rbac_scope."
    }
    precondition {
      condition     = length(local.labeled_service_accounts) == 0 || !(contains(["default", "nullplatform-tools", var.namespace], coalesce(var.workload_namespace, "nullplatform")) || startswith(coalesce(var.workload_namespace, "nullplatform"), "kube-"))
      error_message = "scope \"labeled\" cannot keep the deploy lock in workload_namespace \"${coalesce(var.workload_namespace, "nullplatform")}\": it is reserved, so the ServiceAccount cannot bind itself there. Use a namespace where scopes run, labeled nullplatform=true."
    }
    precondition {
      condition     = length(var.rbac_namespace_roles) == 0 || var.rbac_scope == "labeled"
      error_message = "rbac_namespace_roles only applies when rbac_scope is \"labeled\"."
    }
    precondition {
      condition     = alltrue([for sa in var.worker_service_accounts : length(sa.namespace_roles) == 0 || sa.scope == "labeled"])
      error_message = "worker_service_accounts[*].namespace_roles only applies when scope is \"labeled\"."
    }
  }
}

resource "helm_release" "agent" {
  name       = var.release_name
  chart      = "nullplatform-agent"
  repository = "https://nullplatform.github.io/helm-charts"
  namespace  = var.namespace
  version    = var.nullplatform_agent_helm_version

  # The provider defaults these three to false. Without create_namespace a fresh
  # install dies with `namespaces "<namespace>" not found`; without
  # atomic/cleanup_on_fail a failed upgrade sticks in `failed` with orphaned
  # resources instead of rolling back.
  create_namespace = var.create_namespace
  atomic           = true
  cleanup_on_fail  = true

  wait_for_jobs     = true
  timeout           = 600
  reset_values      = true
  dependency_update = true
  max_history       = 10

  values = [local.nullplatform_agent_values]

  lifecycle {
    replace_triggered_by = [terraform_data.api_key_trigger]
  }
}

# A warning, not an error: the module cannot see which namespaces are labeled.
check "labeled_scope_needs_labeled_namespaces" {
  assert {
    condition     = length(local.labeled_service_accounts) == 0 || var.labeled_namespaces_ready
    error_message = "Scope \"labeled\" is set on ${join(", ", local.labeled_service_accounts)}: it runs scopes with permissions only in namespaces labeled nullplatform=true. Namespaces created by nullplatform carry the label. Label the ones it did not create, where scopes run or the deploy lock is kept (workload_namespace, \"${coalesce(var.workload_namespace, "nullplatform")}\"): kubectl label namespace <namespace> nullplatform=true. The Helm release notes list the ones found without the label. Then set labeled_namespaces_ready = true."
  }
}
