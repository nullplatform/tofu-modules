locals {
  worker_username = "system:serviceaccount:${var.worker_service_account.namespace}:${var.worker_service_account.name}"

  cloud_annotations = {
    gke = []
    aks = ["azure.workload.identity/client-id"]
  }

  allowed_annotations = distinct(concat(
    ["kubectl.kubernetes.io/last-applied-configuration"],
    local.cloud_annotations[var.cloud],
    var.extra_allowed_annotations,
  ))

  values = {
    workerUsername     = local.worker_username
    workerNamespace    = var.worker_service_account.namespace
    sharedIdentity     = contains(var.identities, "application")
    scopeIdentity      = contains(var.identities, "scope")
    namespaceLabels    = var.namespace_labels
    allowedAnnotations = local.allowed_annotations
    exemptGroups       = var.exempt_groups
    validationActions  = var.validation_actions
  }
}
