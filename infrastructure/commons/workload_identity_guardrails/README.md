# Module: workload_identity_guardrails

## Description

Admission policies that keep the nullplatform containers (k8s scope) worker to the identity ServiceAccounts it is meant to create, on GKE and AKS

## Architecture

The module installs one helm_release of a local chart (chart/) holding four ValidatingAdmissionPolicies and their bindings, all cluster-scoped. The inputs become the chart values: the worker's username (system:serviceaccount:<namespace>:<name>), the identity names allowed, the namespace labels, the annotations allowed per cloud and the validation actions. The policies match requests by the worker's username, so they constrain only it, except np-scope-identity-names, which constrains everyone else. The module grants no permission: the worker's RBAC comes with the agent chart.

## Features

- np-scope-identity-worker: the worker creates, changes and deletes only ServiceAccounts named np-scope-<scope id> or np-<application id>-<environment>, in namespaces with namespace_labels other than its own, whose scope_id, application_id and environment labels match the name, with no annotation but the cloud's own
- np-scope-identity-names: nobody but the worker and exempt_groups creates or changes a ServiceAccount with those names, so the names services grant access to are only issued by the worker
- np-scope-identity-namespaces: the worker does not move namespace_labels on an existing namespace
- np-scope-identity-tokens: the worker does not request ServiceAccount tokens, nor manage token Secrets or Helm release records
- validation_actions ["Warn", "Audit"] rolls the policies out without refusing anything

## Basic Usage

```hcl
module "workload_identity_guardrails" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/commons/workload_identity_guardrails?ref=v9.30.0"

  # The ServiceAccount the containers worker runs as (nullplatform/agent worker_service_accounts).
  worker_service_account = { name = "np-worker-containers", namespace = "nullplatform-tools" }
  cloud                  = "gke" # or "aks"

  # Required. ["Warn", "Audit"] reports without refusing; ["Deny"] refuses.
  validation_actions = ["Warn", "Audit"]
}
```

`validation_actions` has no default: each installation chooses. Roll it out with `["Warn", "Audit"]` first, check
the API server audit log and the worker's logs for warnings, then switch to `["Deny"]`.

## Requirements

- Kubernetes 1.30 or later (`admissionregistration.k8s.io/v1` ValidatingAdmissionPolicy).
- The containers worker runs as a ServiceAccount of its own, not shared with other workers: the policies match it by
  username. With the agent shared by several workers, they would constrain all of them.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | ~> 3.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_helm"></a> [helm](#provider\_helm) | ~> 3.0 |

## Resources

| Name | Type |
|------|------|
| [helm_release.this](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cloud"></a> [cloud](#input\_cloud) | Where the scopes run: gke (GKE Workload Identity, IAM.MODE gke) or aks (AKS workload identity, IAM.MODE azure). It sets the annotations the worker may put on a ServiceAccount: none on gke; azure.workload.identity/client-id on aks. | `string` | n/a | yes |
| <a name="input_exempt_groups"></a> [exempt\_groups](#input\_exempt\_groups) | Groups that may still create or change ServiceAccounts with the scopes' reserved names, for break-glass access. | `list(string)` | `["system:masters"]` | no |
| <a name="input_extra_allowed_annotations"></a> [extra\_allowed\_annotations](#input\_extra\_allowed\_annotations) | Annotation keys the worker may put on an identity ServiceAccount besides the cloud's own and kubectl.kubernetes.io/last-applied-configuration. | `list(string)` | `[]` | no |
| <a name="input_identities"></a> [identities](#input\_identities) | Identity ServiceAccounts the scopes create: application for the shared np-<application id>-<environment> (IAM.IDENTITY application), scope for np-scope-<scope id> (IAM.IDENTITY scope). | `list(string)` | `["application", "scope"]` | no |
| <a name="input_namespace_labels"></a> [namespace\_labels](#input\_namespace\_labels) | Labels a namespace must carry for the worker to manage identity ServiceAccounts in it. nullplatform/scopes labels the namespaces it creates nullplatform=true. | `map(string)` | `{ "nullplatform": "true" }` | no |
| <a name="input_release_name"></a> [release\_name](#input\_release\_name) | Name of the Helm release that holds the policies. | `string` | `"np-workload-identity-guardrails"` | no |
| <a name="input_release_namespace"></a> [release\_namespace](#input\_release\_namespace) | Namespace of the Helm release record. The policies themselves are cluster-scoped. Keep it out of reach of the worker's RBAC where possible; the policies also stop the worker from changing Helm release records. | `string` | `"kube-system"` | no |
| <a name="input_validation_actions"></a> [validation\_actions](#input\_validation\_actions) | What the policies do with a request they refuse: ["Deny"] refuses it, ["Warn", "Audit"] only reports it, to roll them out first. No default: choose one. | `list(string)` | n/a | yes |
| <a name="input_worker_service_account"></a> [worker\_service\_account](#input\_worker\_service\_account) | Kubernetes ServiceAccount the containers (k8s scope) worker runs as. It is the only principal allowed to manage the scopes' identity ServiceAccounts, and only those. | `object({ name = string, namespace = string })` | n/a | yes |
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "workload_identity_guardrails",
  "description": "Admission policies that keep the nullplatform containers (k8s scope) worker to the identity ServiceAccounts it is meant to create, on GKE and AKS",
  "architecture": "The module installs one helm_release of a local chart (chart/) holding four ValidatingAdmissionPolicies and their bindings, all cluster-scoped. The inputs become the chart values: the worker's username (system:serviceaccount:<namespace>:<name>), the identity names allowed, the namespace labels, the annotations allowed per cloud and the validation actions. The policies match requests by the worker's username, so they constrain only it, except np-scope-identity-names, which constrains everyone else. The module grants no permission: the worker's RBAC comes with the agent chart.",
  "features": [
    "np-scope-identity-worker: the worker creates, changes and deletes only ServiceAccounts named np-scope-<scope id> or np-<application id>-<environment>, in namespaces with namespace_labels other than its own, whose scope_id, application_id and environment labels match the name, with no annotation but the cloud's own",
    "np-scope-identity-names: nobody but the worker and exempt_groups creates or changes a ServiceAccount with those names, so the names services grant access to are only issued by the worker",
    "np-scope-identity-namespaces: the worker does not move namespace_labels on an existing namespace",
    "np-scope-identity-tokens: the worker does not request ServiceAccount tokens, nor manage token Secrets or Helm release records",
    "validation_actions [\"Warn\", \"Audit\"] rolls the policies out without refusing anything"
  ],
  "inputs": [
    {
      "name": "worker_service_account",
      "description": "Kubernetes ServiceAccount the containers (k8s scope) worker runs as. It is the only principal allowed to manage the scopes' identity ServiceAccounts, and only those.",
      "required": true
    },
    {
      "name": "cloud",
      "description": "Where the scopes run: gke (GKE Workload Identity, IAM.MODE gke) or aks (AKS workload identity, IAM.MODE azure). It sets the annotations the worker may put on a ServiceAccount: none on gke; azure.workload.identity/client-id on aks.",
      "required": true
    },
    {
      "name": "identities",
      "description": "Identity ServiceAccounts the scopes create: application for the shared np-<application id>-<environment> (IAM.IDENTITY application), scope for np-scope-<scope id> (IAM.IDENTITY scope).",
      "required": false
    },
    {
      "name": "namespace_labels",
      "description": "Labels a namespace must carry for the worker to manage identity ServiceAccounts in it. nullplatform/scopes labels the namespaces it creates nullplatform=true.",
      "required": false
    },
    {
      "name": "extra_allowed_annotations",
      "description": "Annotation keys the worker may put on an identity ServiceAccount besides the cloud's own and kubectl.kubernetes.io/last-applied-configuration.",
      "required": false
    },
    {
      "name": "exempt_groups",
      "description": "Groups that may still create or change ServiceAccounts with the scopes' reserved names, for break-glass access.",
      "required": false
    },
    {
      "name": "validation_actions",
      "description": "What the policies do with a request they refuse: [\"Deny\"] refuses it, [\"Warn\", \"Audit\"] only reports it, to roll them out first. No default: choose one.",
      "required": true
    },
    {
      "name": "release_name",
      "description": "Name of the Helm release that holds the policies.",
      "required": false
    },
    {
      "name": "release_namespace",
      "description": "Namespace of the Helm release record. The policies themselves are cluster-scoped. Keep it out of reach of the worker's RBAC where possible; the policies also stop the worker from changing Helm release records.",
      "required": false
    }
  ],
  "outputs": [],
  "hash": "17105853dab70bbd9bf1e0d4bf04b7d2"
}
END_AI_METADATA -->
