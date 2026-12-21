############################################
# Namespaces
# Pre-create namespaces to avoid race condition
# with Helm chart's lookup function (chart v2.36.0+)
############################################

resource "kubernetes_namespace_v1" "nullplatform_tools" {
  metadata {
    name = var.namespace
    labels = {
      name                           = var.namespace
      "app.kubernetes.io/managed-by" = "Helm"
      # The agent creates its workers here, and its admission policy, when
      # turned on, only lets it write in namespaces carrying nullplatform=true.
      # Scopes still do not run here: the k8s scope reserves the namespace its
      # worker runs in, which is this one unless workers run in another one
      nullplatform = "true"
    }
    annotations = {
      "openshift.io/cluster-monitoring" = "true"
      "meta.helm.sh/release-name"       = "nullplatform-base"
      "meta.helm.sh/release-namespace"  = var.namespace
    }
  }
}

resource "kubernetes_namespace_v1" "nullplatform_applications" {
  metadata {
    name = "nullplatform"
    labels = {
      name = "nullplatform"
      # Marks the namespace as managed by nullplatform: the k8s scope trusts
      # namespaces carrying nullplatform=true, as it does the ones it creates,
      # and the agent's admission policy, when turned on, only lets it write
      # in them
      nullplatform = "true"
    }
  }
}

############################################
# Helm Release
############################################

resource "helm_release" "base" {
  name       = "nullplatform-base"
  chart      = var.nullplatform_base_helm_chart
  repository = var.nullplatform_base_helm_repository
  namespace  = var.namespace
  version    = var.nullplatform_base_helm_version

  wait_for_jobs     = true
  timeout           = 600
  reset_values      = true
  dependency_update = true
  max_history       = 10
  values            = [local.nullplatform_base_values]

  depends_on = [
    kubernetes_namespace_v1.nullplatform_tools,
    kubernetes_namespace_v1.nullplatform_applications
  ]
}
