# Module: scope_identities

## Description

Prepares a resource group where the Kubernetes scope worker creates the user-assigned managed identities of the scopes (IAM.MODE azure), with a custom role that only creates empty identities and Azure Policy rules that fix their names, tags and federated credentials

## Architecture

The module creates the resource group (or reads an existing one), a custom azurerm_role_definition assignable only on it, and an azurerm_role_assignment of that role to the worker's principal on the resource group. The role holds the read, write and delete actions of user-assigned identities and of their federated identity credentials, plus the resource group read when worker_reads_resource_group is true, and no Microsoft.Authorization action, so the worker can create identities but never grant them roles. Two custom azurerm_policy_definition resources (mode All) are assigned on the resource group with azurerm_resource_group_policy_assignment, with the effect from policy_effect: one checks the name and tags of user-assigned identities, the other checks the issuer, audiences and subject of federated identity credentials, comparing the subject with the name of the parent identity taken from field('fullName').

## Features

- Creates or reuses a resource group dedicated to the managed identities of the scopes
- Defines a custom role limited to user-assigned identities and their federated credentials, assignable only on that resource group, without any Microsoft.Authorization action
- Assigns the role to the worker's principal on the resource group only
- Leaves out the resource group read when the scope sets IAM.AZURE.LOCATION (worker_reads_resource_group = false)
- Requires identities to be named np-<application_id>-<environment> or np-scope-<scope_id> after their tags, and tagged nullplatform = true
- Requires federated credentials to come from an allowed cluster issuer, with the audience api://AzureADTokenExchange only, and to trust only system:serviceaccount:<namespace>:<name of the identity>
- Refuses federated credentials with a claims matching expression
- Deny by default, with Audit to roll out on a resource group that already has identities

## Basic Usage

```hcl
module "scope_identities" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/azure/scope_identities?ref=v9.30.0"

  resource_group_name = "your-resource-group-name"
  location            = "your-location"
  worker_principal_id = "your-worker-principal-id"
  oidc_issuer_urls    = ["your-cluster-oidc-issuer-url"]

  # Required. Audit reports without refusing (use it first on a resource group
  # that already has identities); Deny refuses.
  policy_effect = "Audit"
}
```

## Using Outputs

```hcl
# The k8s scope's IAM.AZURE settings
locals {
  iam_azure = {
    RESOURCE_GROUP = module.scope_identities.resource_group_name
    LOCATION       = module.scope_identities.location
  }
}
```

## What the worker can do

The worker gets, on the resource group only:

- `Microsoft.ManagedIdentity/userAssignedIdentities/read`, `write`, `delete`
- `Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/read`, `write`, `delete`
- `Microsoft.Resources/subscriptions/resourceGroups/read`, unless `worker_reads_resource_group` is false

Roles are granted to the identities by whoever links a service to the scope, never by the worker.

## Policy rules

User-assigned identities (`Microsoft.ManagedIdentity/userAssignedIdentities`) must:

- be named `np-*`;
- carry `nullplatform = "true"` and an `application_id` tag;
- when named `np-scope-<suffix>`, carry `scope_id = "<suffix>"`;
- otherwise be named `np-<application_id tag>-<environment tag>`.

Federated identity credentials (`Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials`) must:

- have an issuer in `oidc_issuer_urls`, compared as is (AKS issuer URLs end with `/`);
- have exactly one audience, `api://AzureADTokenExchange`;
- have no `claimsMatchingExpression`;
- have the subject `system:serviceaccount:<namespace>:<name>`, with a non-empty namespace and `<name>` equal to the name of the identity the credential belongs to (`first(split(field('fullName'), '/'))`).
- belong to an identity named `np-*`;
- name a namespace in `allowed_namespaces`, when it is set. Empty leaves the namespace to the cluster's admission policies (`commons/workload_identity_guardrails`).

The namespace is not checked: any namespace of an allowed cluster qualifies, so which service accounts of a given name can exist in which namespaces is left to the cluster.

The policies apply to requests that create or update identities and credentials. Identities that already exist in the resource group are only reported as non-compliant until they are changed, and deletes are not checked. Keep other identities (for example those of the agent) out of this resource group.

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->

<!-- BEGIN_AI_METADATA
{
  "name": "scope_identities",
  "description": "Prepares a resource group where the Kubernetes scope worker creates the user-assigned managed identities of the scopes (IAM.MODE azure), with a custom role that only creates empty identities and Azure Policy rules that fix their names, tags and federated credentials",
  "architecture": "The module creates the resource group (or reads an existing one), a custom azurerm_role_definition assignable only on it, and an azurerm_role_assignment of that role to the worker's principal on the resource group. The role holds the read, write and delete actions of user-assigned identities and of their federated identity credentials, plus the resource group read when worker_reads_resource_group is true, and no Microsoft.Authorization action, so the worker can create identities but never grant them roles. Two custom azurerm_policy_definition resources (mode All) are assigned on the resource group with azurerm_resource_group_policy_assignment, with the effect from policy_effect: one checks the name and tags of user-assigned identities, the other checks the issuer, audiences and subject of federated identity credentials, comparing the subject with the name of the parent identity taken from field('fullName').",
  "features": [
    "Creates or reuses a resource group dedicated to the managed identities of the scopes",
    "Defines a custom role limited to user-assigned identities and their federated credentials, assignable only on that resource group, without any Microsoft.Authorization action",
    "Assigns the role to the worker's principal on the resource group only",
    "Leaves out the resource group read when the scope sets IAM.AZURE.LOCATION (worker_reads_resource_group = false)",
    "Requires identities to be named np-<application_id>-<environment> or np-scope-<scope_id> after their tags, and tagged nullplatform = true",
    "Requires federated credentials to come from an allowed cluster issuer, with the audience api://AzureADTokenExchange only, and to trust only system:serviceaccount:<namespace>:<name of the identity>",
    "Refuses federated credentials with a claims matching expression",
    "Deny by default, with Audit to roll out on a resource group that already has identities"
  ],
  "inputs": [
    {
      "name": "resource_group_name",
      "description": "The resource group that holds the managed identities of the scopes (IAM.AZURE.RESOURCE_GROUP of the k8s scope). Keep it for those identities only: the worker can change any identity in it that matches the policies",
      "required": true
    },
    {
      "name": "worker_principal_id",
      "description": "The principal (object) ID of the identity the containers worker runs as. It gets the custom role on the resource group and nothing else from this module",
      "required": true
    },
    {
      "name": "oidc_issuer_urls",
      "description": "The OIDC issuer URLs of the clusters whose service accounts may sign in as the managed identities (az aks show --query oidcIssuerProfile.issuerUrl), compared as is, trailing slash included",
      "required": true
    },
    {
      "name": "create_resource_group",
      "description": "Create the resource group. Set to false to use an existing one, which should hold no other managed identities",
      "required": false
    },
    {
      "name": "location",
      "description": "The Azure region of the resource group. Required when create_resource_group is true",
      "required": false
    },
    {
      "name": "name",
      "description": "Base name of the custom role and the policy definitions and assignments. Role names are unique in the tenant and policy definition names in the subscription: use a different one per resource group",
      "required": false
    },
    {
      "name": "worker_reads_resource_group",
      "description": "Let the worker read the resource group, which it does to learn the location of a new identity when IAM.AZURE.LOCATION is not set. Set to false when the scope sets IAM.AZURE.LOCATION",
      "required": false
    },
    {
      "name": "policy_effect",
      "description": "Effect of the policies on identities and federated credentials that do not follow the rules: Deny refuses the request, Audit only reports it (to roll out on a resource group that already has identities), Disabled turns them off. No default: choose one",
      "required": true
    },
    {
      "name": "tags",
      "description": "A mapping of tags to assign to the resource group when the module creates it",
      "required": false
    }
  ],
  "outputs": [
    "resource_group_name",
    "resource_group_id",
    "location",
    "role_definition_id",
    "role_assignment_id",
    "policy_definition_ids",
    "policy_assignment_ids"
  ],
  "hash": "2295267369512060c599bbec2bc034b1"
}
END_AI_METADATA -->
