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
  worker_orchestrated_packages    = []
}

run "worker_service_account_names_must_be_unique" {
  command = plan

  variables {
    worker_service_accounts = [
      { name = "same", packages = ["containers"] },
      { name = "same", packages = ["scheduled-task"] },
    ]
  }

  expect_failures = [var.worker_service_accounts]
}

run "worker_service_account_packages_cannot_be_empty" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "np-worker", packages = [] }]
  }

  expect_failures = [var.worker_service_accounts]
}

run "worker_service_account_gcp_identity_becomes_annotation" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "np-gcp", packages = ["containers"], gcp_service_account = "sa@proj.iam.gserviceaccount.com" }]
  }

  assert {
    condition     = jsonencode(yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].annotations) == jsonencode({ "iam.gke.io/gcp-service-account" = "sa@proj.iam.gserviceaccount.com" })
    error_message = "gcp_service_account must render the GKE annotation"
  }

  assert {
    condition     = !contains(keys(yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0]), "podLabels")
    error_message = "only azure identities add the workload identity pod label"
  }
}

run "worker_service_account_annotations_override_identity_annotations" {
  command = plan

  variables {
    worker_service_accounts = [{
      name             = "np-aws"
      packages         = ["containers"]
      aws_iam_role_arn = "arn:aws:iam::123456789012:role/one"
      annotations      = { "eks.amazonaws.com/role-arn" = "arn:aws:iam::123456789012:role/two" }
    }]
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0].annotations["eks.amazonaws.com/role-arn"] == "arn:aws:iam::123456789012:role/two"
    error_message = "explicit annotations are merged on top of the identity ones"
  }
}

run "worker_service_account_without_identity_renders_no_annotations_or_extras" {
  command = plan

  variables {
    worker_service_accounts = [{ name = "np-plain", packages = ["containers"] }]
  }

  assert {
    condition     = jsonencode(yamldecode(helm_release.agent.values[0]).worker.serviceAccounts[0]) == jsonencode({ annotations = {}, name = "np-plain", packages = ["containers"], scope = "cluster" })
    error_message = "a bare entry renders only name, packages, empty annotations and the default cluster scope"
  }
}

run "agent_service_account_is_always_rendered_without_cloud_identity" {
  command = plan

  variables {
    cloud_provider = "onprem"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.create == true && yamldecode(helm_release.agent.values[0]).serviceAccount.role.executesScopes == false
    error_message = "RBAC values must render even when there is no IAM role or custom service account name"
  }
}

run "cluster_scope_renders_without_additional_namespaces" {
  command = plan

  variables {
    rbac_scope = "cluster"
  }

  assert {
    condition     = yamldecode(helm_release.agent.values[0]).serviceAccount.scope == "cluster" && !contains(keys(yamldecode(helm_release.agent.values[0]).serviceAccount), "additionalNamespaces")
    error_message = "cluster scope renders alone when no extra namespaces are given"
  }
}
