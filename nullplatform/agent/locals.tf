################################################################################
# Agent repository configuration
################################################################################

locals {

  tags = join(",", [for k in sort(keys(var.tags_selectors)) : "${k}:${var.tags_selectors[k]}"])

  api_key    = var.api_key
  agent_repo = join(",", var.agent_repo)

  default_args = compact([
    "--tags=$(TAGS)",
    "--apikey=$(NP_API_KEY)",
    "--runtime=host",
    "--command-executor-env=NP_API_KEY=$(NP_API_KEY)",
    var.command_executor_debug ? "--command-executor-debug" : "",
    "--webserver-enabled",
    "--command-executor-git-command-repos=$(AGENT_REPO)"
  ])

  cloud_args = {
    aws   = []
    gcp   = []
    azure = []
    oci   = []
  }

  all_args = concat(local.default_args, lookup(local.cloud_args, var.cloud_provider, []))

  default_config = {
    NP_API_KEY = local.api_key
    TAGS       = local.tags
    IMAGE_TAG  = var.image_tag
    AGENT_REPO = local.agent_repo
  }

  # Deploy/DNS settings shared by both the agent container (legacy
  # command-executor exec flow, var.agent_repo) and worker pods
  # (worker_orchestrator) — same values regardless of destination, sent to
  # both unconditionally. 34238fd2 (#554) sent them to only one side and
  # broke installs still relying on the other; a root module can also mix
  # both flows at once (some scopes legacy, some worker-orchestrated), so
  # neither side can be skipped based on var.worker_orchestrator.
  shared_deploy_config = {
    DOMAIN                  = var.domain
    DNS_TYPE                = var.dns_type
    USE_ACCOUNT_SLUG        = var.use_account_slug
    IMAGE_PULL_SECRETS      = var.image_pull_secrets
    CLUSTER_NAME            = var.cluster_name
    TRAFFIC_CONTAINER_IMAGE = "${var.agent_traffic_manager_repository}:${var.agent_traffic_manager_tag}"
    PRIVATE_GATEWAY_NAME    = var.private_gateway_name
    PUBLIC_GATEWAY_NAME     = var.public_gateway_name
    # Both the agent's own scope scripts and the worker read K8S_NAMESPACE
    # for the namespace workloads deploy into (verified against
    # helm-charts/charts/agent and the scopes repo: neither reads a bare
    # "NAMESPACE" key — the chart's only namespace-flavored hardcoded env var
    # is NP_WORKER_NAMESPACE, and the k8s scope's build_context resolves
    # NAMESPACE_OVERRIDE/K8S_NAMESPACE only). A plain "NAMESPACE" key used to
    # be sent too (removed here) — it had no consumer.
    K8S_NAMESPACE = var.workload_namespace
  }

  # Cloud-specific slice of shared_deploy_config. PRIVATE_DOMAIN is
  # deliberately absent: var.private_domain was dropped in 34238fd2 (#554)
  # and is not coming back — pass it through extra_envs if a scope still
  # reads it.
  shared_cloud_config = {
    azure = {
      PRIVATE_HOSTED_ZONE_RG = var.private_hosted_zone_rg
      RESOURCE_GROUP         = var.azure_resource_group
      AZURE_SUBSCRIPTION_ID  = var.azure_subscription_id
      AZURE_CLIENT_SECRET    = var.azure_client_secret
      AZURE_CLIENT_ID        = var.azure_client_id
      AZURE_TENANT_ID        = var.azure_tenant_id
    }
  }

  # Cloud-specific slice of the agent container's own env: shared_cloud_config
  # plus AWS_IAM_ROLE_ARN, which the agent assumes directly (the worker gets
  # its AWS identity via serviceAccountName in a patch instead, see
  # worker_common_patches).
  cloud_config = merge(local.shared_cloud_config, {
    aws = {
      AWS_IAM_ROLE_ARN = var.aws_iam_role_arn
    }
  })

  # Drop nulls: a null reaching templatefile fails with an error that names no
  # variable, before any precondition gets to report the actual missing input.
  all_config = {
    for k, v in merge(
      local.default_config,
      local.deploy_config,
      lookup(local.cloud_config, var.cloud_provider, {}),
      var.extra_envs,
    ) : k => v if v != null
  }

  # Template paths per ingress stack. "alb" sends empty values so the k8s scope
  # falls back to its own defaults (AWS Load Balancer Controller Ingress).
  # "istio" points at the Gateway API templates the scopes image bakes in —
  # the path differs by execution context: worker_orchestrator = true runs the
  # k8s scope inside its own worker pod, image rooted at /app/pkg; false runs
  # it via the legacy command-executor exec flow inside the agent container,
  # where the scopes repo lands under the agent user's home instead. An
  # explicit service_template / initial_ingress_path / blue_green_ingress_path
  # wins over either — that's the only override point; there's no separate
  # per-stack default variable, since a module call pins one ingress_stack for
  # the life of the install and the universal override already covers pointing
  # at a different image path if the scopes image ever moves these.
  ingress_stack_templates = {
    alb = {
      SERVICE_TEMPLATE        = ""
      INITIAL_INGRESS_PATH    = ""
      BLUE_GREEN_INGRESS_PATH = ""
    }
    istio = var.worker_orchestrator ? {
      SERVICE_TEMPLATE        = "/app/pkg/k8s/deployment/templates/istio/service.yaml.tpl"
      INITIAL_INGRESS_PATH    = "/app/pkg/k8s/deployment/templates/istio/initial-httproute.yaml.tpl"
      BLUE_GREEN_INGRESS_PATH = "/app/pkg/k8s/deployment/templates/istio/blue-green-httproute.yaml.tpl"
      } : {
      SERVICE_TEMPLATE        = "/home/agent/.np/nullplatform/scopes/k8s/deployment/templates/istio/service.yaml.tpl"
      INITIAL_INGRESS_PATH    = "/home/agent/.np/nullplatform/scopes/k8s/deployment/templates/istio/initial-httproute.yaml.tpl"
      BLUE_GREEN_INGRESS_PATH = "/home/agent/.np/nullplatform/scopes/k8s/deployment/templates/istio/blue-green-httproute.yaml.tpl"
    }
  }
  stack_templates = local.ingress_stack_templates[var.ingress_stack]

  # Resolved once and shared by the agent env and the worker patch: an
  # explicit path always wins over the one ingress_stack derives.
  ingress_paths = {
    SERVICE_TEMPLATE        = var.service_template != "" ? var.service_template : local.stack_templates.SERVICE_TEMPLATE
    INITIAL_INGRESS_PATH    = var.initial_ingress_path != "" ? var.initial_ingress_path : local.stack_templates.INITIAL_INGRESS_PATH
    BLUE_GREEN_INGRESS_PATH = var.blue_green_ingress_path != "" ? var.blue_green_ingress_path : local.stack_templates.BLUE_GREEN_INGRESS_PATH
  }

  # Deploy/DNS settings sent to both the agent container's own env
  # (all_config below) and worker pods (worker_all_config): shared_deploy_config
  # plus the ingress paths. The same three paths the worker gets, so both
  # execution paths render the same ingress stack. With ingress_stack =
  # "alb" these are exactly the raw var values, as they were before 34238fd2.
  deploy_config = merge(
    local.shared_deploy_config,
    local.ingress_paths,
  )

  worker_all_config = {
    for k, v in merge(
      local.deploy_config,
      lookup(local.shared_cloud_config, var.cloud_provider, {}),
      var.extra_envs,
    ) : k => v if v != null
  }

  pod_labels = var.cloud_provider == "azure" && var.azure_workload_identity ? {
    "azure.workload.identity/use" = "true"
  } : {}

  # The WI webhook sets AZURE_CLIENT_ID from this annotation, overriding envFrom.
  azure_sa_client_id = var.cloud_provider == "azure" && var.azure_workload_identity && var.azure_client_id != null ? var.azure_client_id : ""

  # Generic identity — one patch per package in
  # var.worker_orchestrated_packages, so any worker-orchestrated package's pod
  # (not just "containers") gets the agent's own ServiceAccount (to assume its
  # role's trusted AWS roles). Resources are not set here: every worker gets
  # the same ones from the base patch (worker_resources_patches).
  #
  # Built only while var.worker_orchestrator is true; with the toggle off the
  # module writes no worker block at all, so there is nothing to patch.
  worker_common_patches = var.worker_orchestrator ? [
    for pkg in var.worker_orchestrated_packages : {
      target = { package = pkg }
      merge = merge(
        { spec = var.service_account_name != "" ? { serviceAccountName = var.service_account_name } : {} },
        length(local.pod_labels) > 0 ? { metadata = { labels = local.pod_labels } } : {}
      )
    }
  ] : []

  # Environment variables for the workers that run the k8s scope.
  #
  # The k8s scope reads its settings from env vars (DNS_TYPE, K8S_NAMESPACE,
  # the template paths, CLUSTER_NAME, ...). local.worker_all_config holds all
  # of them. This block turns that map into one pod patch per package listed
  # in var.worker_k8s_packages, so every one of those workers boots with the
  # same variables.
  #
  # With var.worker_k8s_packages = ["containers"] the result is a single patch:
  #
  #   - target: { package: containers }
  #     merge:
  #       spec:
  #         containers:
  #           - name: worker
  #             env:
  #               - { name: DNS_TYPE, value: external_dns }
  #               - { name: K8S_NAMESPACE, value: nullplatform }
  #               ...
  #
  # With ["containers", "scheduled-task"] you get two patches with the same
  # env, one per package. Packages not in the list get none of these vars.
  worker_k8s_env_patches = var.worker_orchestrator ? [
    for pkg in var.worker_k8s_packages : {
      target = { package = pkg }
      merge = {
        spec = {
          containers = [
            {
              name = "worker"
              env  = [for k, v in local.worker_all_config : { name = k, value = v }]
            }
          ]
        }
      }
    }
  ] : []

  # Disruption protection for every worker: an empty target matches all of
  # them, whatever package they run. First in the list so a per-package patch
  # (or var.worker.patches) can still override an annotation.
  worker_annotation_patches = var.worker_orchestrator && length(var.worker_pod_annotations) > 0 ? [
    {
      target = {}
      merge  = { metadata = { annotations = var.worker_pod_annotations } }
    }
  ] : []

  # Empty requests/limits maps are dropped so they render nothing. The
  # deprecated var.worker_memory_limit, when set, still wins for the memory
  # limit, now for every worker.
  agent_resources = var.resources == null ? {} : { for k, v in var.resources : k => v if length(v) > 0 }
  worker_resources_input = merge(
    { requests = {}, limits = {} },
    var.worker_resources == null ? {} : var.worker_resources,
  )
  worker_resources_merged = {
    requests = local.worker_resources_input.requests
    limits = merge(
      local.worker_resources_input.limits,
      var.worker_memory_limit != null ? { memory = var.worker_memory_limit } : {}
    )
  }
  worker_resources = { for k, v in local.worker_resources_merged : k => v if length(v) > 0 }

  # The same resources for every worker, whatever its package: an empty target
  # matches all of them. Only var.worker.patches, applied last, can still
  # resize a single package.
  worker_resources_patches = var.worker_orchestrator && length(local.worker_resources) > 0 ? [
    {
      target = {}
      merge = {
        spec = {
          containers = [
            { name = "worker", resources = local.worker_resources }
          ]
        }
      }
    }
  ] : []

  worker_defaults = {
    backend           = "kubernetes"
    serviceAccounts   = local.worker_service_accounts
    allowedRegistries = ["public.ecr.aws/nullplatform/*"]
    patches           = concat(local.worker_annotation_patches, local.worker_resources_patches, local.worker_common_patches, local.worker_k8s_env_patches)
    # Reap worker-orchestrated pods (and their Deployments) after 30m with no
    # activity. Previously unset (NP_WORKER_IDLE_TTL empty), which disables
    # the reaper entirely — stale workers from old package revisions or
    # removed packages accumulate forever instead of being cleaned up.
    # Override per-install via var.worker.idleTTL (see its docs for the
    # shape) if a longer/shorter window is needed.
    idleTTL = "30m"
  }

  # Consumed by the template only while var.worker_orchestrator is true. With
  # the toggle off the template omits the top-level "worker" key entirely, so
  # the chart keeps its own worker defaults and nothing is patched — the two
  # patch lists above are empty in that mode as well.
  worker_final = merge(
    local.worker_defaults,
    try({ for k, v in var.worker : k => v if !contains(["patches", "allowedRegistries"], k) }, {}),
    {
      patches           = concat(local.worker_defaults.patches, try(var.worker.patches, []))
      allowedRegistries = distinct(concat(local.worker_defaults.allowedRegistries, try(var.worker.allowedRegistries, [])))
    }
  )

  topology_spread = var.topology_spread_constraints_enabled ? merge(
    { enabled = true },
    length(var.topology_spread_constraints) == 0 ? {} : {
      constraints = [
        for c in var.topology_spread_constraints : merge(
          { for k, v in c : k => v if v != null && k != "labelSelector" },
          c.labelSelector == null ? {} : {
            labelSelector = merge(
              c.labelSelector.matchLabels == null ? {} : { matchLabels = c.labelSelector.matchLabels },
              c.labelSelector.matchExpressions == null ? {} : {
                matchExpressions = [for e in c.labelSelector.matchExpressions : { for k, v in e : k => v if v != null }]
              },
            )
          },
        )
      ]
    },
  ) : null

  # Single combined values document — worker is just another top-level key
  # of the same agent chart values, not a second Helm values layer.
  nullplatform_agent_values = templatefile("${path.module}/templates/nullplatform_agent_values.tmpl.yaml", {
    args                   = local.all_args
    config_values          = local.all_config
    image_tag              = var.image_tag
    image_repository       = var.image_repository
    image_pull_secret_name = var.image_pull_secret_name
    aws_iam_role_arn       = var.cloud_provider == "aws" ? var.aws_iam_role_arn : ""
    init_scripts           = var.init_scripts
    service_account_name   = var.service_account_name
    executes_scopes        = local.executes_scopes
    rbac_scope             = var.rbac_scope == null ? "" : var.rbac_scope
    rbac_additional_ns     = var.rbac_additional_namespaces
    rbac_rules             = local.rbac_rules
    rbac_namespace_roles   = local.rbac_namespace_roles
    pod_labels             = local.pod_labels
    azure_sa_client_id     = local.azure_sa_client_id
    worker_orchestrator    = var.worker_orchestrator
    worker                 = local.worker_final
    liveness_probe         = var.liveness_probe
    readiness_probe        = var.readiness_probe
    startup_probe          = var.startup_probe
    pod_annotations        = var.pod_annotations
    termination_grace      = var.termination_grace_period_seconds
    shutdown_drain_timeout = var.shutdown_drain_timeout_seconds
    pod_disruption_budget  = var.pod_disruption_budget
    node_selector          = var.node_selector
    tolerations            = var.tolerations
    resources              = local.agent_resources
    replicas               = var.replicas
    affinity               = var.affinity
    topology_spread        = local.topology_spread
    admission_policy = merge(var.admission_policy, {
      # The chart's keys are camelCase
      tools_namespace       = var.admission_policy.tools_namespace
      namespace_labels      = var.admission_policy.namespace_labels
      namespace_annotations = var.admission_policy.namespace_annotations
      allowed_writes = [for w in var.admission_policy.allowed_writes : {
        namespaces      = w.namespaces
        apiGroups       = w.api_groups
        resources       = w.resources
        managedBy       = w.managed_by
        serviceAccounts = w.service_accounts
      }]
    })
  })
}

# What the chart reserves in its admission policy, to refuse at plan time a
# deploy lock the labeled ServiceAccount could never bind itself in. Mirrors
# the chart's agent.lockNamespaces and the policy's reserved names.
locals {
  # The chart's own namespace value, which this module leaves at its default
  chart_agent_namespace = "nullplatform-tools"
  worker_namespaces = distinct(compact(concat(
    [try(var.worker.namespace, null) != null && try(var.worker.namespace, "") != "" ? var.worker.namespace : local.chart_agent_namespace],
    [for p in concat(try(var.worker.pins, []), try(var.worker.rules, [])) : try(p.namespace, "")],
  )))
  reserved_namespaces = distinct(concat(
    ["default", var.admission_policy.tools_namespace, local.chart_agent_namespace],
    local.worker_namespaces,
    var.admission_policy.reserved_namespaces,
    length(local.labeled_service_accounts) > 0 ? concat(["gateways"], flatten([for nr in concat(var.rbac_namespace_roles, flatten([for sa in var.worker_service_accounts : sa.namespace_roles])) : nr.namespaces])) : [],
  ))
  reserved_prefixes = ["kube-", "openshift-"]

  # Env the deploy lock namespace is read from: the agent config, then every
  # worker patch (the chart only reads patches when workers are enabled)
  lock_env_sources = concat(
    # Only the two namespace keys, unmarked: all_config also holds the API key
    [{ for k in ["NP_DEPLOY_LOCK_NAMESPACE", "K8S_NAMESPACE"] : k => try(nonsensitive(tostring(local.all_config[k])), tostring(local.all_config[k])) if can(tostring(local.all_config[k])) }],
    var.worker_orchestrator ? flatten([for p in local.worker_final.patches : [
      for c in try(p.merge.spec.containers, []) : { for e in try(c.env, []) : e.name => tostring(e.value) if try(e.value, null) != null && try(tostring(e.value), "") != "" }
    ]]) : [],
  )
  lock_namespaces_found    = distinct(compact([for s in local.lock_env_sources : lookup(s, "NP_DEPLOY_LOCK_NAMESPACE", "") != "" ? s["NP_DEPLOY_LOCK_NAMESPACE"] : lookup(s, "K8S_NAMESPACE", "")]))
  lock_namespaces          = length(local.lock_namespaces_found) > 0 ? local.lock_namespaces_found : ["nullplatform"]
  reserved_lock_namespaces = [for ns in local.lock_namespaces : ns if contains(local.reserved_namespaces, ns) || anytrue([for p in local.reserved_prefixes : startswith(ns, p)])]
}

locals {
  executes_scopes = length(var.agent_repo) > 0 || (var.worker_orchestrator && length(var.worker_orchestrated_packages) > 0)

  rbac_rules = [for rule in var.rbac_rules : { for k, v in rule : k => v if v != null }]

  rbac_namespace_roles = [for nr in var.rbac_namespace_roles : merge(
    { namespaces = nr.namespaces },
    length(nr.rules) > 0 ? { rules = [for rule in nr.rules : { for k, v in rule : k => v if v != null }] } : {},
  )]

  # ServiceAccounts that create their own RoleBinding in labeled namespaces.
  labeled_service_accounts = concat(
    var.rbac_scope == "labeled" ? ["the agent (rbac_scope)"] : [],
    [for sa in var.worker_service_accounts : sa.name if sa.scope == "labeled"],
  )

  worker_service_accounts = [
    for sa in var.worker_service_accounts : merge(
      {
        name     = sa.name
        packages = sa.packages
        scope    = sa.scope
        annotations = merge(
          { for k, v in {
            "eks.amazonaws.com/role-arn"        = sa.aws_iam_role_arn
            "azure.workload.identity/client-id" = sa.azure_client_id
            "iam.gke.io/gcp-service-account"    = sa.gcp_service_account
          } : k => v if v != null },
          sa.annotations,
        )
      },
      sa.azure_client_id != null ? { podLabels = { "azure.workload.identity/use" = "true" } } : {},
      length(sa.additional_namespaces) > 0 ? { additionalNamespaces = sa.additional_namespaces } : {},
      length(sa.namespace_roles) > 0 ? { namespaceRoles = [for nr in sa.namespace_roles : merge(
        { namespaces = nr.namespaces },
        length(nr.rules) > 0 ? { rules = [for rule in nr.rules : { for k, v in rule : k => v if v != null }] } : {},
      )] } : {},
      length(sa.rules) > 0 ? { rules = [for rule in sa.rules : { for k, v in rule : k => v if v != null }] } : {},
    )
  ]
}
