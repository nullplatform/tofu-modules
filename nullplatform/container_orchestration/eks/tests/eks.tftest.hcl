mock_provider "nullplatform" {}

variables {
  nrn                     = "organization=myorg:account=myaccount"
  cluster_name            = "my-eks-cluster"
  traffic_manager_version = "1.8.0"
}

run "eks_provider_type" {
  command = plan

  assert {
    condition     = nullplatform_provider_config.eks_config.type == "eks-configuration"
    error_message = "Provider config type should be 'eks-configuration'"
  }

  assert {
    condition     = nullplatform_provider_config.eks_config.nrn == "organization=myorg:account=myaccount"
    error_message = "NRN should match input"
  }
}

run "attributes_contain_cluster" {
  command = plan

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "my-eks-cluster")
    error_message = "Attributes should contain the cluster name"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "nullplatform")
    error_message = "Attributes should contain the default namespace"
  }
}

run "namespace_accepts_a_pattern" {
  command = plan

  variables {
    namespace_application_default = "{.namespace.slug}"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).cluster.namespace == "{.namespace.slug}"
    error_message = "cluster.namespace should carry the pattern as is, for the scope to render it"
  }
}

run "optional_fields_excluded_when_empty" {
  command = plan

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "balancer")
    error_message = "Attributes should not contain balancer when not set"
  }

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "network")
    error_message = "Attributes should not contain network when not set"
  }

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "resource_management")
    error_message = "Attributes should not contain resource_management when not set"
  }

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "security")
    error_message = "Attributes should not contain security when not set"
  }

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "object_modifiers")
    error_message = "Attributes should not contain object_modifiers when not set"
  }
}

run "with_use_nullplatform_namespace" {
  command = plan

  variables {
    use_nullplatform_namespace = true
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "use_nullplatform_namespace")
    error_message = "Attributes should contain use_nullplatform_namespace when enabled"
  }
}

run "without_use_nullplatform_namespace" {
  command = plan

  variables {
    use_nullplatform_namespace = false
  }

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "use_nullplatform_namespace")
    error_message = "Attributes should not contain use_nullplatform_namespace when disabled"
  }
}

run "with_balancer" {
  command = plan

  variables {
    public_balancer_name  = "my-public-balancer"
    private_balancer_name = "my-private-balancer"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "balancer")
    error_message = "Attributes should contain balancer"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "my-public-balancer")
    error_message = "Attributes should contain public balancer name"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "my-private-balancer")
    error_message = "Attributes should contain private balancer name"
  }
}

run "with_network" {
  command = plan

  variables {
    balancer_group_suffix = "my-suffix"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "network")
    error_message = "Attributes should contain network"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "my-suffix")
    error_message = "Attributes should contain balancer group suffix"
  }
}

run "with_resource_management" {
  command = plan

  variables {
    memory_cpu_ratio              = "2048"
    memory_request_to_limit_ratio = "1"
    max_cores_multiplier          = "3"
    max_milicores                 = "4000"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "resource_management")
    error_message = "Attributes should contain resource_management"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "2048")
    error_message = "Attributes should contain memory_cpu_ratio value"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "4000")
    error_message = "Attributes should contain max_milicores value"
  }
}

run "with_security" {
  command = plan

  variables {
    image_pull_secrets   = ["image-pull-secret-nullplatform"]
    service_account_name = "my-service-account"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "security")
    error_message = "Attributes should contain security"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "image-pull-secret-nullplatform")
    error_message = "Attributes should contain image pull secret"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "my-service-account")
    error_message = "Attributes should contain service account name"
  }
}

run "with_traffic_manager" {
  command = plan

  variables {
    traffic_manager_version = "1.8.0"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "traffic_manager")
    error_message = "Attributes should contain traffic_manager"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "1.8.0")
    error_message = "Attributes should contain traffic manager version"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).traffic_manager.port == 80
    error_message = "traffic manager port should default to 80 (the spec default the API would inject)"
  }
}

run "with_traffic_manager_port" {
  command = plan

  variables {
    traffic_manager_port = 10080
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "\"port\":10080")
    error_message = "Attributes should contain the traffic manager port"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "\"version\":\"1.8.0\"")
    error_message = "Setting the port must not drop the traffic manager version"
  }
}

run "with_object_modifiers" {
  command = plan

  variables {
    object_modifiers = [
      {
        selector = ".spec.template.spec.containers[0].resources.limits.memory"
        action   = "update"
        type     = "deployment"
        value    = "512Mi"
      }
    ]
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "object_modifiers")
    error_message = "Attributes should contain object_modifiers"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "deployment")
    error_message = "Attributes should contain modifier type"
  }
}

run "with_dimensions" {
  command = plan

  variables {
    dimensions = {
      "Environment" = "production"
    }
  }

  assert {
    condition     = nullplatform_provider_config.eks_config.dimensions["Environment"] == "production"
    error_message = "Dimensions should contain Environment=production"
  }
}

run "with_custom_namespace" {
  command = plan

  variables {
    namespace_application_default = "custom-namespace"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "custom-namespace")
    error_message = "Attributes should contain custom namespace"
  }
}

run "with_all_options" {
  command = plan

  variables {
    use_nullplatform_namespace    = true
    public_balancer_name          = "my-public-balancer"
    private_balancer_name         = "my-private-balancer"
    balancer_group_suffix         = "my-suffix"
    memory_cpu_ratio              = "4096"
    memory_request_to_limit_ratio = "2"
    max_cores_multiplier          = "4"
    max_milicores                 = "8000"
    image_pull_secrets            = ["secret-one", "secret-two"]
    service_account_name          = "full-sa"
    traffic_manager_version       = "beta"
    object_modifiers = [
      {
        selector = ".metadata.labels.app"
        action   = "add"
        type     = "service"
        value    = "my-app"
      }
    ]
    dimensions = {
      "Environment" = "staging"
    }
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "use_nullplatform_namespace")
    error_message = "Attributes should contain use_nullplatform_namespace"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "balancer")
    error_message = "Attributes should contain balancer"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "network")
    error_message = "Attributes should contain network"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "resource_management")
    error_message = "Attributes should contain resource_management"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "security")
    error_message = "Attributes should contain security"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "traffic_manager")
    error_message = "Attributes should contain traffic_manager"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "object_modifiers")
    error_message = "Attributes should contain object_modifiers"
  }

  assert {
    condition     = nullplatform_provider_config.eks_config.dimensions["Environment"] == "staging"
    error_message = "Dimensions should contain Environment=staging"
  }
}

################################################################################
# Version pinning
################################################################################

# The default used to be "latest", so an apply with no code change could move the deployed
# version. There is no default now -- the caller has to name one -- and this is the guard
# that a moving reference cannot reach the provider config by any route.
run "no_moving_reference_reaches_the_provider_config" {
  command = plan

  assert {
    condition     = !strcontains(nullplatform_provider_config.eks_config.attributes, "latest")
    error_message = "no attribute may reference a moving tag"
  }

  assert {
    condition     = strcontains(nullplatform_provider_config.eks_config.attributes, "\"version\":\"1.8.0\"")
    error_message = "the version the caller supplied must reach the provider config"
  }
}

run "naming_qualified_by_default" {
  command = plan

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).naming == {
      strategy           = "qualified"
      deployment_pattern = "{.application.slug}-{.scope.slug}-{.deployment.id}"
      scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
    }
    error_message = "Naming should default to qualified with the spec's default patterns (the API would inject them)"
  }
}

run "naming_qualified_strategy" {
  command = plan

  variables {
    naming_strategy = "qualified"
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).naming == {
      strategy           = "qualified"
      deployment_pattern = "{.application.slug}-{.scope.slug}-{.deployment.id}"
      scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
    }
    error_message = "naming should carry the strategy plus the default patterns the module now sends"
  }
}

run "naming_custom_patterns" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "{.namespace.slug}-{.application.slug}-{.deployment.id}"
    naming_scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).naming == {
      strategy           = "custom"
      deployment_pattern = "{.namespace.slug}-{.application.slug}-{.deployment.id}"
      scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
    }
    error_message = "naming should carry strategy and both patterns"
  }
}

run "naming_rejects_unknown_strategy" {
  command = plan

  variables {
    naming_strategy = "slugs"
  }

  expect_failures = [var.naming_strategy]
}

run "naming_rejects_invalid_deployment_pattern" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "{.application.slug}/{.deployment.id}"
  }

  expect_failures = [var.naming_deployment_pattern]
}

run "naming_rejects_too_long_scope_pattern" {
  command = plan

  variables {
    naming_strategy      = "custom"
    naming_scope_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.naming_scope_pattern]
}

run "naming_rejects_invalid_scope_pattern" {
  command = plan

  variables {
    naming_strategy      = "custom"
    naming_scope_pattern = "{.scope.slug} {.scope.id}"
  }

  expect_failures = [var.naming_scope_pattern]
}

run "naming_accepts_deployment_pattern_at_length_limit" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  assert {
    condition     = length(jsondecode(nullplatform_provider_config.eks_config.attributes).naming.deployment_pattern) == 200
    error_message = "a 200 character deployment pattern should be accepted"
  }
}

run "naming_rejects_too_long_deployment_pattern" {
  command = plan

  variables {
    naming_strategy           = "custom"
    naming_deployment_pattern = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.naming_deployment_pattern]
}

run "additional_gateways_absent_by_default" {
  command = plan

  assert {
    condition     = !contains(keys(try(jsondecode(nullplatform_provider_config.eks_config.attributes).gateway, {})), "additional_public_gateways")
    error_message = "gateway should not carry additional_public_gateways when not set"
  }

  assert {
    condition     = !contains(keys(try(jsondecode(nullplatform_provider_config.eks_config.attributes).gateway, {})), "additional_private_gateways")
    error_message = "gateway should not carry additional_private_gateways when not set"
  }
}

run "additional_public_gateways_omit_unset_namespace" {
  command = plan

  variables {
    additional_public_gateways = [
      { name = "edge", namespace = "istio-edge" },
      { name = "public-gateway-eu" },
    ]
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway.additional_public_gateways == [
      { name = "edge", namespace = "istio-edge" },
      { name = "public-gateway-eu" },
    ]
    error_message = "additional_public_gateways should keep each entry and drop the namespace that was not set"
  }

  assert {
    condition     = !contains(keys(jsondecode(nullplatform_provider_config.eks_config.attributes).gateway), "additional_private_gateways")
    error_message = "additional_private_gateways should stay out when only the public list is set"
  }
}

run "additional_private_gateways" {
  command = plan

  variables {
    additional_private_gateways = [
      { name = "internal.edge", namespace = "istio-internal" },
    ]
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway.additional_private_gateways == [
      { name = "internal.edge", namespace = "istio-internal" },
    ]
    error_message = "additional_private_gateways should reach the provider config"
  }
}

run "additional_gateways_reject_invalid_name" {
  command = plan

  variables {
    additional_public_gateways = [{ name = "Edge_Gateway" }]
  }

  expect_failures = [var.additional_public_gateways]
}

run "additional_gateways_reject_invalid_namespace" {
  command = plan

  variables {
    additional_private_gateways = [{ name = "edge", namespace = "istio.edge" }]
  }

  expect_failures = [var.additional_private_gateways]
}

run "gateway_absent_by_default" {
  command = plan

  assert {
    condition     = !contains(keys(jsondecode(nullplatform_provider_config.eks_config.attributes)), "gateway")
    error_message = "Attributes should not contain gateway when no gateway setting is set"
  }
}

run "gateway_main_settings" {
  command = plan

  variables {
    gateway_namespace    = "istio-ingress"
    public_gateway_name  = "public-gateway"
    private_gateway_name = "private-gateway"
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway == {
      namespace    = "istio-ingress"
      public_name  = "public-gateway"
      private_name = "private-gateway"
    }
    error_message = "gateway should carry the namespace and both gateway names"
  }
}

run "gateway_only_additional_gateways" {
  command = plan

  variables {
    additional_public_gateways = [{ name = "edge" }]
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway == {
      additional_public_gateways = [{ name = "edge" }]
    }
    error_message = "gateway should carry only the additional gateways when the main ones are not set"
  }
}

run "main_gateway_names_accept_dns_subdomains" {
  command = plan

  variables {
    gateway_namespace    = "istio-ingress"
    public_gateway_name  = "public.edge"
    private_gateway_name = "0-internal"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway.public_name == "public.edge"
    error_message = "a dotted public gateway name should be accepted, as it is for additional gateways"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).gateway.private_name == "0-internal"
    error_message = "a private gateway name starting with a digit should be accepted"
  }
}

run "main_gateway_rejects_uppercase_public_name" {
  command = plan

  variables {
    public_gateway_name = "Public-Gateway"
  }

  expect_failures = [var.public_gateway_name]
}

run "main_gateway_rejects_invalid_private_name" {
  command = plan

  variables {
    private_gateway_name = "private_gateway"
  }

  expect_failures = [var.private_gateway_name]
}

run "main_gateway_rejects_dotted_namespace" {
  command = plan

  variables {
    gateway_namespace = "istio.ingress"
  }

  expect_failures = [var.gateway_namespace]
}

run "service_to_service_absent_by_default" {
  command = plan

  assert {
    condition = nullplatform_provider_config.eks_config.attributes == jsonencode({
      cluster = {
        id        = "my-eks-cluster"
        namespace = "nullplatform"
      }
      naming = {
        deployment_pattern = "{.application.slug}-{.scope.slug}-{.deployment.id}"
        scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
        strategy           = "qualified"
      }
      traffic_manager = {
        port    = 80
        version = "1.8.0"
      }
    })
    error_message = "gateway.service_to_service should not be sent when service_to_service_enabled is not set"
  }
}

run "service_to_service_enabled_is_sent" {
  command = plan

  variables {
    service_to_service_enabled = true
  }

  assert {
    condition = nullplatform_provider_config.eks_config.attributes == jsonencode({
      cluster = {
        id        = "my-eks-cluster"
        namespace = "nullplatform"
      }
      gateway = {
        service_to_service = {
          enabled = true
        }
      }
      naming = {
        deployment_pattern = "{.application.slug}-{.scope.slug}-{.deployment.id}"
        scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
        strategy           = "qualified"
      }
      traffic_manager = {
        port    = 80
        version = "1.8.0"
      }
    })
    error_message = "gateway.service_to_service should carry only enabled"
  }
}

run "service_to_service_disabled_is_sent" {
  command = plan

  variables {
    service_to_service_enabled = false
  }

  assert {
    condition = nullplatform_provider_config.eks_config.attributes == jsonencode({
      cluster = {
        id        = "my-eks-cluster"
        namespace = "nullplatform"
      }
      gateway = {
        service_to_service = {
          enabled = false
        }
      }
      naming = {
        deployment_pattern = "{.application.slug}-{.scope.slug}-{.deployment.id}"
        scope_pattern      = "{.application.slug}-{.scope.slug}-{.scope.id}"
        strategy           = "qualified"
      }
      traffic_manager = {
        port    = 80
        version = "1.8.0"
      }
    })
    error_message = "an explicit false should be sent, to turn the feature off over an inherited provider"
  }
}

run "with_alb_autocreate" {
  command = plan

  variables {
    public_balancer_name           = "my-public-balancer"
    alb_autocreate_enabled         = true
    alb_autocreate_name_prefix     = "spin-auto-"
    alb_autocreate_timeout_seconds = 600
  }

  assert {
    condition = jsondecode(nullplatform_provider_config.eks_config.attributes).balancer == {
      public_name                = "my-public-balancer"
      autocreate_enabled         = true
      autocreate_name_prefix     = "spin-auto-"
      autocreate_timeout_seconds = 600
    }
    error_message = "Balancer should carry the autocreate settings with their types"
  }
}

run "with_alb_autocreate_disabled" {
  command = plan

  variables {
    alb_autocreate_enabled = false
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).balancer == { autocreate_enabled = false }
    error_message = "An explicit false should be sent, not dropped"
  }
}

run "without_alb_autocreate" {
  command = plan

  variables {
    public_balancer_name = "my-public-balancer"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).balancer == { public_name = "my-public-balancer" }
    error_message = "Balancer should not contain autocreate keys when unset"
  }
}

run "rejects_long_alb_autocreate_name_prefix" {
  command = plan

  variables {
    alb_autocreate_name_prefix = "a-prefix-that-is-too-long"
  }

  expect_failures = [var.alb_autocreate_name_prefix]
}

run "rejects_uppercase_alb_autocreate_name_prefix" {
  command = plan

  variables {
    alb_autocreate_name_prefix = "Spin-"
  }

  expect_failures = [var.alb_autocreate_name_prefix]
}

run "rejects_non_integer_alb_autocreate_timeout" {
  command = plan

  variables {
    alb_autocreate_timeout_seconds = 1.5
  }

  expect_failures = [var.alb_autocreate_timeout_seconds]
}

run "rejects_zero_alb_autocreate_timeout" {
  command = plan

  variables {
    alb_autocreate_timeout_seconds = 0
  }

  expect_failures = [var.alb_autocreate_timeout_seconds]
}

run "traffic_proxy_absent_by_default" {
  command = plan

  assert {
    condition     = !can(jsondecode(nullplatform_provider_config.eks_config.attributes).traffic_manager.traffic_proxy)
    error_message = "traffic_proxy must be omitted when unset, so the agent's TRAFFIC_PROXY keeps applying"
  }
}

run "with_traffic_proxy" {
  command = plan

  variables {
    traffic_proxy = "istio"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).traffic_manager.traffic_proxy == "istio"
    error_message = "Attributes should contain the traffic proxy"
  }

  assert {
    condition     = jsondecode(nullplatform_provider_config.eks_config.attributes).traffic_manager.version == "1.8.0"
    error_message = "Setting the proxy must not drop the traffic manager version"
  }
}

run "rejects_unknown_traffic_proxy" {
  command = plan

  variables {
    traffic_proxy = "envoy"
  }

  expect_failures = [var.traffic_proxy]
}
