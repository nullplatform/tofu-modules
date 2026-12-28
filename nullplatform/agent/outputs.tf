output "np_basepath" {
  description = "Directory the agent clones repos into. Pass it to scope_definition_agent_association.repo_path (with /nullplatform/scopes appended) and service_definition_agent_association.base_clone_path so legacy channel cmdlines match the image."
  value       = local.np_basepath
}

output "release_name" {
  description = "Name of the agent's Helm release."
  value       = helm_release.agent.name
}

output "namespace" {
  description = "Namespace the agent runs in."
  value       = helm_release.agent.namespace
}

output "service_account_name" {
  description = "ServiceAccount the agent runs as."
  value       = var.service_account_name
}

output "tags" {
  description = "Tags the agent registers with, as the --tags string that notification channels select on."
  value       = local.tags
}

output "executes_scopes" {
  description = "Whether the agent runs scopes itself (agent_repo set, or workers sharing its ServiceAccount) and so keeps the scopes' RBAC rules."
  value       = local.executes_scopes
}

output "rbac_scope" {
  description = "Where the agent's RBAC rules apply, \"namespace\" or \"cluster\": rbac_scope when set, else what the chart picks (namespace when it only orchestrates workers). The agent id is not an output: it exists only once the agent registers with the API key."
  value       = coalesce(var.rbac_scope, var.worker_orchestrator && !local.executes_scopes ? "namespace" : "cluster")
}
