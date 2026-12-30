mock_provider "helm" {}
mock_provider "kubernetes" {}

variables {
  k8s_provider                   = "eks"
  nullplatform_base_helm_version = "2.44.0"
  logging_controller_image_tag   = "1.6.0"
}

############################################
# Gateway API CRD ref
############################################

run "gateway_api_crd_ref_defaults_to_istio_1_31_ref" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "gatewayApiCrdRef: \"v1.6.0\"")
    error_message = "gatewayApiCrdRef should default to v1.6.0, matching Istio 1.31"
  }
}

run "gateway_api_crd_ref_override" {
  command = plan

  variables {
    gateway_api_crd_ref = "v1.6.1"
  }

  assert {
    condition     = strcontains(output.rendered_values, "gatewayApiCrdRef: \"v1.6.1\"")
    error_message = "gatewayApiCrdRef should reflect the overridden ref"
  }
}

run "install_gateway_v2_crd_defaults_to_true" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "installGatewayV2Crd: true")
    error_message = "install_gateway_v2_crd should default to true so CRDs actually reconcile to gateway_api_crd_ref"
  }
}

run "install_gateway_v2_crd_override" {
  command = plan

  variables {
    install_gateway_v2_crd = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "installGatewayV2Crd: false")
    error_message = "install_gateway_v2_crd should still be overridable to false"
  }
}

############################################
# applicationLogs toggle
############################################

run "application_logs_enabled_by_default" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "applicationLogs:")
    error_message = "rendered values must include applicationLogs section"
  }

  assert {
    condition     = strcontains(output.rendered_values, "enabled: true\n  mountDockerContainers")
    error_message = "applicationLogs.enabled should default to true"
  }
}

run "application_logs_disabled" {
  command = plan

  variables {
    logging_application_logs_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "enabled: false\n  mountDockerContainers")
    error_message = "applicationLogs.enabled should be false when disabled"
  }
}

############################################
# mountDockerContainers toggle
############################################

run "mount_docker_containers_disabled_by_default" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "mountDockerContainers: false")
    error_message = "mountDockerContainers should default to false"
  }
}

run "mount_docker_containers_enabled" {
  command = plan

  variables {
    logging_mount_docker_containers = true
  }

  assert {
    condition     = strcontains(output.rendered_values, "mountDockerContainers: true")
    error_message = "mountDockerContainers should be true when enabled"
  }
}

run "istio_access_logs_disabled_by_default" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "istioAccessLogs:\n    enabled: false")
    error_message = "istioAccessLogs should default to false"
  }
}

run "istio_access_logs_enabled" {
  command = plan

  variables {
    logging_istio_access_logs_enabled = true
  }

  assert {
    condition     = strcontains(output.rendered_values, "istioAccessLogs:\n    enabled: true")
    error_message = "istioAccessLogs should be true when enabled"
  }
}

############################################
# Datadog logs/metrics split
############################################

run "datadog_logs_and_metrics_enabled_by_default" {
  command = plan

  variables {
    datadog_enabled = true
    datadog_api_key = "dd-test-key"
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: true\n    metricsEnabled: true\n    apiKey: \"dd-test-key\"")
    error_message = "datadog logsEnabled and metricsEnabled should both default to true"
  }
}

run "datadog_logs_disabled" {
  command = plan

  variables {
    datadog_enabled      = true
    datadog_api_key      = "dd-test-key"
    datadog_logs_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: false")
    error_message = "datadog logsEnabled should be false"
  }

  assert {
    condition     = strcontains(output.rendered_values, "metricsEnabled: true")
    error_message = "datadog metricsEnabled should remain true when only logs are disabled"
  }
}

run "datadog_metrics_disabled" {
  command = plan

  variables {
    datadog_enabled         = true
    datadog_api_key         = "dd-test-key"
    datadog_metrics_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "metricsEnabled: false")
    error_message = "datadog metricsEnabled should be false"
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: true")
    error_message = "datadog logsEnabled should remain true when only metrics are disabled"
  }
}

############################################
# Dynatrace logs/metrics split
############################################

run "dynatrace_logs_and_metrics_enabled_by_default" {
  command = plan

  variables {
    dynatrace_enabled        = true
    dynatrace_api_key        = "dt-test-key"
    dynatrace_environment_id = "dt-env-123"
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: true\n    metricsEnabled: true\n    apiKey: \"dt-test-key\"")
    error_message = "dynatrace logsEnabled and metricsEnabled should both default to true"
  }
}

run "dynatrace_logs_disabled" {
  command = plan

  variables {
    dynatrace_enabled        = true
    dynatrace_api_key        = "dt-test-key"
    dynatrace_environment_id = "dt-env-123"
    dynatrace_logs_enabled   = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: false")
    error_message = "dynatrace logsEnabled should be false"
  }
}

run "dynatrace_metrics_disabled" {
  command = plan

  variables {
    dynatrace_enabled         = true
    dynatrace_api_key         = "dt-test-key"
    dynatrace_environment_id  = "dt-env-123"
    dynatrace_metrics_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "metricsEnabled: false")
    error_message = "dynatrace metricsEnabled should be false"
  }
}

############################################
# New Relic logs/metrics split
############################################

run "newrelic_logs_and_metrics_enabled_by_default" {
  command = plan

  variables {
    newrelic_enabled     = true
    newrelic_license_key = "nr-test-key"
    newrelic_region      = "US"
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: true\n    metricsEnabled: true\n    licenseKey: \"nr-test-key\"")
    error_message = "newrelic logsEnabled and metricsEnabled should both default to true"
  }
}

run "newrelic_logs_disabled" {
  command = plan

  variables {
    newrelic_enabled      = true
    newrelic_license_key  = "nr-test-key"
    newrelic_region       = "US"
    newrelic_logs_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "logsEnabled: false")
    error_message = "newrelic logsEnabled should be false"
  }
}

run "newrelic_metrics_disabled" {
  command = plan

  variables {
    newrelic_enabled         = true
    newrelic_license_key     = "nr-test-key"
    newrelic_region          = "US"
    newrelic_metrics_enabled = false
  }

  assert {
    condition     = strcontains(output.rendered_values, "metricsEnabled: false")
    error_message = "newrelic metricsEnabled should be false"
  }
}

############################################
# public gateway name + load balancer type
############################################

run "gateway_public_name_defaults_to_gateway_public" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "name: \"gateway-public\"")
    error_message = "public gateway name should default to gateway-public so existing installs keep their Gateway and HTTPRoute parentRefs"
  }
}

run "gateway_public_name_override" {
  command = plan

  variables {
    gateway_public_name = "internet-facing"
  }

  assert {
    condition     = strcontains(output.rendered_values, "name: \"internet-facing\"")
    error_message = "public gateway name should be overridable to match container-orchestration.gateway.public_name"
  }
}

run "gateway_public_load_balancer_type_defaults_to_external" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "loadBalancerType: \"external\"")
    error_message = "public gateway loadBalancerType should default to external"
  }
}

run "gateway_public_load_balancer_type_internal" {
  command = plan

  variables {
    gateway_public_load_balancer_type = "internal"
  }

  assert {
    condition     = strcontains(output.rendered_values, "loadBalancerType: \"internal\"\n")
    error_message = "public gateway loadBalancerType should be settable to internal for Cloudflare Tunnel / VPN setups"
  }
}

run "gateway_public_azure_load_balancer_subnet" {
  command = plan

  variables {
    gateway_public_azure_load_balancer_subnet = "snet-aks-lab"
  }

  assert {
    condition     = strcontains(output.rendered_values, "subnet: \"snet-aks-lab\"")
    error_message = "public gateway azure subnet should be wired into the rendered public.azure block"
  }
}

run "internal_azure_load_balancer_subnet_defaults_to_empty" {
  command = plan

  # The old default was the literal "load_balancer", which is the key a subnet
  # usually has in a subnets_definition map rather than its resource name. That
  # annotated the internal gateway with a subnet that does not exist, and Azure
  # answers a missing scope with 403 AuthorizationFailed, which reads like an
  # RBAC problem instead of a wrong name. Empty lets Azure pick the subnet.
  assert {
    condition     = strcontains(output.rendered_values, "azure_load_balancer_subnet: \"\"")
    error_message = "internal gateway azure subnet should default to empty so Azure selects the subnet"
  }
}

run "internal_azure_load_balancer_subnet" {
  command = plan

  variables {
    internal_azure_load_balancer_subnet = "subnet-4"
  }

  assert {
    condition     = strcontains(output.rendered_values, "azure_load_balancer_subnet: \"subnet-4\"")
    error_message = "internal gateway azure subnet should be wired into the rendered internal block"
  }
}

############################################
# Container image repository/tag overrides
############################################

run "logs_controller_image_defaults_to_pinned_tag" {
  command = plan

  assert {
    condition     = strcontains(output.rendered_values, "image: \"public.ecr.aws/nullplatform/k8s-logs-controller:1.6.0\"")
    error_message = "logs controller image should default to the pinned repository:tag"
  }
}

run "logs_controller_image_tag_overridden" {
  command = plan

  variables {
    logging_controller_image_tag = "1.7.0"
  }

  assert {
    condition     = strcontains(output.rendered_values, "image: \"public.ecr.aws/nullplatform/k8s-logs-controller:1.7.0\"")
    error_message = "logs controller tag should be overridable without touching the repository"
  }
}

run "logs_controller_image_repository_overridden" {
  command = plan

  # Redirect to a private mirror/ECR pull-through cache without needing to also
  # know or restate the tag.
  variables {
    logging_controller_image_repository = "123456789012.dkr.ecr.us-east-1.amazonaws.com/k8s-logs-controller"
  }

  assert {
    condition     = strcontains(output.rendered_values, "image: \"123456789012.dkr.ecr.us-east-1.amazonaws.com/k8s-logs-controller:1.6.0\"")
    error_message = "logs controller repository should be overridable without touching the tag"
  }
}

# The chart dropped the control plane agent sidecar (helm-charts ddf5332), so
# the module must not render an image for it, and the old inputs must stay
# accepted so existing configurations keep planning.
run "control_plane_agent_image_is_not_rendered" {
  command = plan

  assert {
    condition     = !strcontains(output.rendered_values, "controlplane-agent") && !strcontains(output.rendered_values, "controlPlane:") && !strcontains(output.rendered_values, "nullplatform:\n  apiKey")
    error_message = "the base values must carry neither a control plane block nor an API key: the chart uses neither"
  }
}

run "deprecated_control_plane_agent_inputs_are_still_accepted" {
  command = plan

  variables {
    control_plane_enabled                = false
    control_plane_agent_image_tag        = "0.9.2"
    control_plane_agent_image_repository = "public.ecr.aws/nullplatform/controlplane-agent"
    np_api_key                           = "test-api-key"
  }

  # Passing them is accepted but flagged: the deprecation check must fire.
  expect_failures = [check.control_plane_agent_inputs_deprecated]

  assert {
    condition     = !strcontains(output.rendered_values, "controlplane-agent") && !strcontains(output.rendered_values, "controlPlane:") && !strcontains(output.rendered_values, "test-api-key")
    error_message = "the deprecated inputs must be ignored: no control plane block and no API key in the values"
  }
}

############################################
# In-cluster gateway (service-to-service)
############################################

run "in_cluster_gateway_defaults" {
  command = plan

  assert {
    condition     = output.rendered_values == file("tests/fixtures/in_cluster_gateway_default_values.yaml")
    error_message = "gateway.inCluster.ports should default to [8080]"
  }
}

run "in_cluster_gateway_ports" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.47.0"
    gateway_in_cluster_ports       = [80, 8080]
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.inCluster.ports == [80, 8080]
    error_message = "gateway.inCluster should carry the ports"
  }
}

run "in_cluster_gateway_rejects_reserved_port" {
  command = plan

  variables {
    gateway_in_cluster_ports = [80, 15021]
  }

  expect_failures = [var.gateway_in_cluster_ports]
}

run "in_cluster_gateway_rejects_443" {
  command = plan

  variables {
    gateway_in_cluster_ports = [443]
  }

  expect_failures = [var.gateway_in_cluster_ports]
}

run "in_cluster_gateway_rejects_out_of_range_port" {
  command = plan

  variables {
    gateway_in_cluster_ports = [70000]
  }

  expect_failures = [var.gateway_in_cluster_ports]
}

run "in_cluster_gateway_rejects_duplicate_ports" {
  command = plan

  variables {
    gateway_in_cluster_ports = [80, 80]
  }

  expect_failures = [var.gateway_in_cluster_ports]
}

run "in_cluster_mtls_enabled" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.48.0"
    gateway_in_cluster_mtls        = true
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.inCluster.mtls == true
    error_message = "gateway.inCluster.mtls should render true"
  }
}

run "in_cluster_mtls_accepts_later_major" {
  command = plan

  variables {
    nullplatform_base_helm_version = "3.0.0"
    gateway_in_cluster_mtls        = true
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.inCluster.mtls == true
    error_message = "a 3.x chart should accept gateway_in_cluster_mtls"
  }
}

run "in_cluster_mtls_accepts_local_chart" {
  command = plan

  variables {
    nullplatform_base_helm_repository = null
    nullplatform_base_helm_chart      = "../helm-charts/charts/base"
    nullplatform_base_helm_version    = "2.47.0"
    gateway_in_cluster_mtls           = true
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.inCluster.mtls == true
    error_message = "a local chart should accept gateway_in_cluster_mtls whatever the version"
  }
}

run "in_cluster_mtls_rejects_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.47.0"
    gateway_in_cluster_mtls        = true
  }

  expect_failures = [var.gateway_in_cluster_mtls]
}

############################################
# Namespaces
############################################

run "applications_namespace_labeled_nullplatform" {
  command = plan

  assert {
    condition     = kubernetes_namespace_v1.nullplatform_applications.metadata[0].labels["nullplatform"] == "true"
    error_message = "The nullplatform namespace should carry nullplatform=true, the label that marks the namespaces scopes run in"
  }
}

run "tools_namespace_labeled_nullplatform" {
  command = plan

  assert {
    condition     = kubernetes_namespace_v1.nullplatform_tools.metadata[0].labels["nullplatform"] == "true"
    error_message = "The agent namespace should carry nullplatform=true: the agent creates its workers there"
  }
}

############################################
# Additional gateways
############################################

run "gateway_additional_defaults_to_empty_list" {
  command = plan

  assert {
    condition     = yamldecode(output.rendered_values).gateway.additional == []
    error_message = "gateway.additional should render as an empty list when gateway_additional is not set"
  }
}

run "gateway_additional_fills_chart_keys_and_defaults" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_additional = [
      { name = "gateway-edge" },
      {
        name               = "gateway-edge-public"
        load_balancer_type = "external"
        tls_secret_name    = "wildcard-tls-edge"
        autoscaling        = { min_replicas = 3, max_replicas = 20 }
        aws                = { name = "k8s-np-edge-public", security_group_id = "sg-0123" }
        addresses          = [{ value = "10.0.0.20" }]
      },
    ]
  }

  assert {
    condition = yamldecode(output.rendered_values).gateway.additional[0] == {
      name             = "gateway-edge"
      enabled          = true
      loadBalancerType = "internal"
      tlsSecretName    = ""
      addresses        = []
      autoscaling      = { minReplicas = 2, maxReplicas = 10 }
      aws              = { name = "gateway-edge", securityGroups = "", dns_name = "" }
      azure            = { subnet = "", networkSecurityGroup = "" }
      gcp              = { firewallRule = "" }
      oci              = { subnet = "", securityListManagementMode = "", networkSecurityGroupIds = "" }
    }
    error_message = "an entry with only a name should render the chart's keys, aws.name = name and empty strings for the chart defaults"
  }

  assert {
    condition = (
      yamldecode(output.rendered_values).gateway.additional[1].loadBalancerType == "external" &&
      yamldecode(output.rendered_values).gateway.additional[1].tlsSecretName == "wildcard-tls-edge" &&
      yamldecode(output.rendered_values).gateway.additional[1].autoscaling == { minReplicas = 3, maxReplicas = 20 } &&
      yamldecode(output.rendered_values).gateway.additional[1].aws.name == "k8s-np-edge-public" &&
      yamldecode(output.rendered_values).gateway.additional[1].aws.securityGroups == "sg-0123" &&
      yamldecode(output.rendered_values).gateway.additional[1].addresses == [{ type = "IPAddress", value = "10.0.0.20" }]
    )
    error_message = "overrides should map to loadBalancerType, tlsSecretName, autoscaling, aws.name, aws.securityGroups and addresses"
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.public.name == "gateway-public"
    error_message = "gateway_additional must not change the built-in gateways"
  }
}

run "gateway_additional_rejects_duplicate_names" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_additional             = [{ name = "gateway-edge" }, { name = "gateway-edge" }]
  }

  expect_failures = [var.gateway_additional]
}

run "gateway_additional_rejects_built_in_names" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_additional             = [{ name = "gateway-public" }]
  }

  expect_failures = [var.gateway_additional]
}

run "gateway_additional_rejects_invalid_load_balancer_type" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_additional             = [{ name = "gateway-edge", load_balancer_type = "public" }]
  }

  expect_failures = [var.gateway_additional]
}

run "gateway_additional_rejects_invalid_name" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_additional             = [{ name = "Gateway_Edge" }]
  }

  expect_failures = [var.gateway_additional]
}

run "gateway_additional_rejects_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.45.1"
    gateway_additional             = [{ name = "gateway-edge" }]
  }

  expect_failures = [var.gateway_additional]
}

run "gateway_additional_accepts_later_major" {
  command = plan

  variables {
    nullplatform_base_helm_version = "3.0.0"
    gateway_additional             = [{ name = "gateway-edge" }]
  }

  assert {
    condition     = length(yamldecode(output.rendered_values).gateway.additional) == 1
    error_message = "a 3.x chart should accept gateway_additional"
  }
}

############################################
# Chart source
############################################

run "chart_source_defaults_to_published_repository" {
  command = plan

  assert {
    condition     = helm_release.base.repository == "https://nullplatform.github.io/helm-charts" && helm_release.base.chart == "nullplatform-base"
    error_message = "the base chart should come from the published nullplatform repository by default"
  }
}

run "chart_source_local_path_skips_version_check" {
  command = plan

  variables {
    nullplatform_base_helm_repository = null
    nullplatform_base_helm_chart      = "../helm-charts/charts/base"
    nullplatform_base_helm_version    = "2.45.1"
    gateway_additional                = [{ name = "gateway-edge" }]
  }

  assert {
    condition     = helm_release.base.repository == null && helm_release.base.chart == "../helm-charts/charts/base"
    error_message = "a null repository should install the chart from the given local path"
  }

  assert {
    condition     = length(yamldecode(output.rendered_values).gateway.additional) == 1
    error_message = "a local chart should accept gateway_additional whatever nullplatform_base_helm_version says"
  }
}

############################################
# Route ownership and attachment
############################################

run "route_policies_default" {
  command = plan

  assert {
    condition = yamldecode(output.rendered_values).gateway.routeAttachment == {
      enforcement  = "Warn"
      allowedUsers = ["system:serviceaccount:nullplatform-tools:nullplatform-agent"]
    } && yamldecode(output.rendered_values).gateway.inCluster.routeOwnership == true
    error_message = "routeAttachment should default to Warn with only the agent, and routeOwnership to true"
  }
}

run "route_attachment_deny_with_extra_users" {
  command = plan

  variables {
    nullplatform_base_helm_version       = "2.47.0"
    gateway_route_attachment_enforcement = "Deny"
    gateway_route_attachment_service_accounts = [
      { name = "np-agent" },
      { name = "scope-worker", namespace = "nullplatform" },
    ]
    gateway_route_attachment_allowed_users = ["ci-deployer"]
    gateway_in_cluster_route_ownership     = false
  }

  assert {
    condition = yamldecode(output.rendered_values).gateway.routeAttachment == {
      enforcement  = "Deny"
      allowedUsers = ["system:serviceaccount:nullplatform-tools:np-agent", "system:serviceaccount:nullplatform:scope-worker", "ci-deployer"]
    } && yamldecode(output.rendered_values).gateway.inCluster.routeOwnership == false
    error_message = "Deny should list the ServiceAccounts (namespace defaulting to var.namespace) and then the extra users; routeOwnership should render false"
  }
}

run "route_attachment_rejects_unknown_enforcement" {
  command = plan

  variables {
    nullplatform_base_helm_version       = "2.47.0"
    gateway_route_attachment_enforcement = "Audit"
  }

  expect_failures = [var.gateway_route_attachment_enforcement]
}

run "route_attachment_rejects_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version       = "2.46.0"
    gateway_route_attachment_enforcement = "Deny"
  }

  expect_failures = [var.gateway_route_attachment_enforcement]
}

run "route_ownership_off_rejects_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version     = "2.46.0"
    gateway_in_cluster_route_ownership = false
  }

  expect_failures = [var.gateway_in_cluster_route_ownership]
}

run "route_attachment_service_accounts_reject_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version            = "2.46.0"
    gateway_route_attachment_service_accounts = [{ name = "np-agent" }]
  }

  expect_failures = [var.gateway_route_attachment_enforcement]
}

run "in_cluster_ports_warn_on_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
    gateway_in_cluster_ports       = [80, 8080]
  }

  expect_failures = [check.gateway_in_cluster_ports_need_chart_2_47]
}

run "in_cluster_ports_default_does_not_warn_on_old_chart" {
  command = plan

  variables {
    nullplatform_base_helm_version = "2.46.0"
  }

  assert {
    condition     = yamldecode(output.rendered_values).gateway.inCluster.ports == [8080]
    error_message = "the default ports should plan without warnings on any chart"
  }
}
