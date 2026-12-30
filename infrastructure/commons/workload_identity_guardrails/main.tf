# Admission policies that keep the containers (k8s scope) worker to the
# identity ServiceAccounts it is meant to create, and keep their names to it:
#
# - np-scope-identity-worker: the worker may create, change and delete only
#   ServiceAccounts named np-scope-<scope id> or np-<application id>-<environment>,
#   in namespaces with namespace_labels, whose labels match the name
#   (scope_id, application_id, environment), with no annotation but the
#   cloud's own.
# - np-scope-identity-names: nobody else (but exempt_groups) may create or
#   change a ServiceAccount with those names. Grants made by services follow
#   the name, so only the worker issues it.
# - np-scope-identity-namespaces: the worker does not move namespace_labels on
#   an existing namespace.
# - np-scope-identity-tokens: the worker does not request ServiceAccount
#   tokens, nor manage token Secrets or Helm release records.
#
# The worker gets no new permission here: its RBAC comes with the agent.
# Kubernetes 1.30 or later (ValidatingAdmissionPolicy v1).
resource "helm_release" "this" {
  name             = var.release_name
  namespace        = var.release_namespace
  create_namespace = false
  chart            = "${path.module}/chart"
  # The chart ships with the module: its version is the one in Chart.yaml.
  version = yamldecode(file("${path.module}/chart/Chart.yaml")).version

  values = [yamlencode(local.values)]
}
