mock_provider "helm" {}

variables {
  worker_service_account = { name = "np-worker-containers", namespace = "nullplatform-tools" }
  cloud                  = "gke"
  validation_actions     = ["Deny"]
}

run "gke_defaults" {
  command = plan

  assert {
    condition     = helm_release.this.namespace == "kube-system"
    error_message = "the release record should live outside the worker's namespace by default"
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).workerUsername == "system:serviceaccount:nullplatform-tools:np-worker-containers"
    error_message = "the policies should match the worker's ServiceAccount"
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).workerNamespace == "nullplatform-tools"
    error_message = "the policies should know the worker's namespace, where it manages no identity"
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).allowedAnnotations == ["kubectl.kubernetes.io/last-applied-configuration"]
    error_message = "on gke the worker may put no cloud annotation"
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).sharedIdentity && yamldecode(helm_release.this.values[0]).scopeIdentity
    error_message = "both identity kinds should be allowed by default"
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).validationActions == ["Deny"]
    error_message = "the policies should deny by default"
  }
}

run "aks_allows_the_workload_identity_client_id" {
  command = plan

  variables {
    cloud = "aks"
  }

  assert {
    condition     = contains(yamldecode(helm_release.this.values[0]).allowedAnnotations, "azure.workload.identity/client-id")
    error_message = "on aks the worker may annotate the client id"
  }
}

run "per_scope_identities_only" {
  command = plan

  variables {
    identities = ["scope"]
  }

  assert {
    condition     = !yamldecode(helm_release.this.values[0]).sharedIdentity && yamldecode(helm_release.this.values[0]).scopeIdentity
    error_message = "only np-scope-<scope id> should be allowed"
  }
}

run "audit_rollout" {
  command = plan

  variables {
    validation_actions = ["Warn", "Audit"]
  }

  assert {
    condition     = yamldecode(helm_release.this.values[0]).validationActions == ["Warn", "Audit"]
    error_message = "the rollout actions should reach the bindings"
  }
}

run "unknown_cloud_is_refused" {
  command = plan

  variables {
    cloud = "eks"
  }

  expect_failures = [var.cloud]
}

run "deny_with_warn_is_refused" {
  command = plan

  variables {
    validation_actions = ["Deny", "Warn"]
  }

  expect_failures = [var.validation_actions]
}

run "unknown_identity_is_refused" {
  command = plan

  variables {
    identities = ["namespace"]
  }

  expect_failures = [var.identities]
}
