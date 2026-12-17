###############################################################################
# RESOURCE GROUP
###############################################################################

resource "azurerm_resource_group" "this" {
  count = var.create_resource_group ? 1 : 0

  name     = var.resource_group_name
  location = var.location
  tags     = var.tags

  lifecycle {
    precondition {
      condition     = var.location != null
      error_message = "location is required when create_resource_group is true."
    }
  }
}

data "azurerm_resource_group" "this" {
  count = var.create_resource_group ? 0 : 1

  name = var.resource_group_name
}

locals {
  resource_group_id       = var.create_resource_group ? azurerm_resource_group.this[0].id : data.azurerm_resource_group.this[0].id
  resource_group_location = var.create_resource_group ? azurerm_resource_group.this[0].location : data.azurerm_resource_group.this[0].location

  identity_type = "Microsoft.ManagedIdentity/userAssignedIdentities"
  credential    = "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials"

  # The name of the identity a federated credential belongs to: fullName is
  # <identity>/<credential>.
  parent_identity_name = "first(split(field('fullName'), '/'))"
  # The subject split on ':', empty when the credential has no subject.
  subject_parts = "split(coalesce(field('${local.credential}/subject'), ''), ':')"
}

###############################################################################
# CUSTOM ROLE: EMPTY MANAGED IDENTITIES ONLY
###############################################################################

# The worker creates, reads and deletes user-assigned identities and their
# federated credentials in the resource group, and nothing else: no
# Microsoft.Authorization action, so it never grants roles to them.
resource "azurerm_role_definition" "worker" {
  name        = var.name
  scope       = local.resource_group_id
  description = "Create and delete user-assigned managed identities and their federated credentials in one resource group, without granting them roles"

  permissions {
    actions = concat(
      [
        "Microsoft.ManagedIdentity/userAssignedIdentities/read",
        "Microsoft.ManagedIdentity/userAssignedIdentities/write",
        "Microsoft.ManagedIdentity/userAssignedIdentities/delete",
        "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/read",
        "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/write",
        "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials/delete",
      ],
      var.worker_reads_resource_group ? ["Microsoft.Resources/subscriptions/resourceGroups/read"] : [],
    )
    not_actions = []
  }

  assignable_scopes = [local.resource_group_id]
}

resource "azurerm_role_assignment" "worker" {
  scope              = local.resource_group_id
  role_definition_id = azurerm_role_definition.worker.role_definition_resource_id
  principal_id       = var.worker_principal_id
  principal_type     = "ServicePrincipal"
}

###############################################################################
# POLICY: USER-ASSIGNED IDENTITIES
###############################################################################

# Every user-assigned identity in the resource group is named like the
# Kubernetes service account of a scope, and its tags say whose it is:
#   np-<application_id tag>-<environment tag>  shared by an application's scopes in an environment
#   np-scope-<scope_id tag>                     a scope's own (IAM.IDENTITY scope)
# and it carries nullplatform = "true".
resource "azurerm_policy_definition" "identities" {
  name         = "${var.name}-identities"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "${var.name}: managed identities follow the scope naming"
  description  = "User-assigned managed identities are named np-<application_id>-<environment> or np-scope-<scope_id> after their tags, and are tagged nullplatform = true"

  metadata = jsonencode({ category = "Managed Identity" })

  parameters = jsonencode({
    effect = {
      type          = "String"
      allowedValues = ["Deny", "Audit", "Disabled"]
      defaultValue  = "Deny"
      metadata      = { displayName = "Effect" }
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = local.identity_type },
        {
          anyOf = [
            { field = "name", notLike = "np-*" },
            { field = "tags['nullplatform']", notEquals = "true" },
            { field = "tags['application_id']", exists = false },
            # A scope's own identity: scope_id is the name's suffix.
            {
              allOf = [
                { field = "name", like = "np-scope-*" },
                {
                  field     = "tags['scope_id']"
                  notEquals = "[if(greater(length(field('name')), 9), substring(field('name'), 9), '')]"
                },
              ]
            },
            # A shared identity: the name is made of its tags.
            {
              allOf = [
                { field = "name", notLike = "np-scope-*" },
                {
                  field     = "name"
                  notEquals = "[concat('np-', coalesce(field('tags[''application_id'']'), ''), '-', coalesce(field('tags[''environment'']'), ''))]"
                },
              ]
            },
          ]
        },
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

###############################################################################
# POLICY: FEDERATED IDENTITY CREDENTIALS
###############################################################################

# Every federated credential lets one service account, named like its identity,
# of one of the allowed clusters sign in:
#   issuer    one of oidc_issuer_urls
#   namespace one of allowed_namespaces, when set
#   audiences exactly ["api://AzureADTokenExchange"]
#   subject   system:serviceaccount:<namespace>:<name of the identity>
#   no claimsMatchingExpression (a credential that matches several subjects)
resource "azurerm_policy_definition" "federated_credentials" {
  name         = "${var.name}-federated-credentials"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "${var.name}: federated credentials trust the identity's service account"
  description  = "Federated credentials of user-assigned managed identities come from an allowed cluster issuer, use the AKS workload identity audience and trust only the Kubernetes service account named like the identity"

  metadata = jsonencode({ category = "Managed Identity" })

  parameters = jsonencode({
    effect = {
      type          = "String"
      allowedValues = ["Deny", "Audit", "Disabled"]
      defaultValue  = "Deny"
      metadata      = { displayName = "Effect" }
    }
    allowedIssuers = {
      type     = "Array"
      metadata = { displayName = "Allowed OIDC issuers", description = "OIDC issuer URLs of the clusters" }
    }
    allowedNamespaces = {
      type         = "Array"
      metadata     = { displayName = "Allowed namespaces", description = "Namespaces the subject may name; empty allows any" }
      defaultValue = []
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = local.credential },
        {
          anyOf = [
            { not = { field = "${local.credential}/issuer", in = "[parameters('allowedIssuers')]" } },
            { field = "${local.credential}/claimsMatchingExpression", exists = true },
            { count = { field = "${local.credential}/audiences[*]" }, notEquals = 1 },
            {
              count = {
                field = "${local.credential}/audiences[*]"
                where = { field = "${local.credential}/audiences[*]", notEquals = "api://AzureADTokenExchange" }
              }
              greater = 0
            },
            # Credentials only on the scopes' identities, never on another
            # identity left in the resource group.
            { value = "[${local.parent_identity_name}]", notLike = "np-*" },
            { field = "${local.credential}/subject", notLike = "system:serviceaccount:*:*" },
            { value = "[length(${local.subject_parts})]", notEquals = 4 },
            {
              allOf = [
                { value = "[length(parameters('allowedNamespaces'))]", greater = 0 },
                { value = "[if(equals(length(${local.subject_parts}), 4), ${local.subject_parts}[2], '')]", notIn = "[parameters('allowedNamespaces')]" },
              ]
            },
            {
              value  = "[if(equals(length(${local.subject_parts}), 4), ${local.subject_parts}[2], '')]"
              equals = ""
            },
            {
              value     = "[if(equals(length(${local.subject_parts}), 4), ${local.subject_parts}[3], '')]"
              notEquals = "[${local.parent_identity_name}]"
            },
          ]
        },
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

###############################################################################
# POLICY ASSIGNMENTS
###############################################################################

resource "azurerm_resource_group_policy_assignment" "identities" {
  name                 = "${var.name}-identities"
  display_name         = azurerm_policy_definition.identities.display_name
  resource_group_id    = local.resource_group_id
  policy_definition_id = azurerm_policy_definition.identities.id

  parameters = jsonencode({
    effect = { value = var.policy_effect }
  })

  non_compliance_message {
    content = "Managed identities in this resource group must be named np-<application_id>-<environment> or np-scope-<scope_id> after their tags, and be tagged nullplatform = true."
  }
}

resource "azurerm_resource_group_policy_assignment" "federated_credentials" {
  name                 = "${var.name}-federated-credentials"
  display_name         = azurerm_policy_definition.federated_credentials.display_name
  resource_group_id    = local.resource_group_id
  policy_definition_id = azurerm_policy_definition.federated_credentials.id

  parameters = jsonencode({
    effect            = { value = var.policy_effect }
    allowedIssuers    = { value = var.oidc_issuer_urls }
    allowedNamespaces = { value = var.allowed_namespaces }
  })

  non_compliance_message {
    content = "Federated credentials in this resource group must come from an allowed cluster issuer, use the audience api://AzureADTokenExchange and trust only system:serviceaccount:<namespace>:<name of the managed identity>."
  }
}
