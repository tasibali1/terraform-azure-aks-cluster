output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "resource_group_name" {
  description = "Resource group holding the cluster and its networking."
  value       = azurerm_resource_group.this.name
}

output "acr_login_server" {
  description = "Login server for the container registry."
  value       = azurerm_container_registry.this.login_server
}

# Convenience output for scripting/CI, but for day-to-day cluster access
# prefer `az aks get-credentials -g <rg> -n <cluster>` - it merges into
# your local kubeconfig and refreshes AAD tokens correctly, whereas this
# raw config can go stale and doesn't handle AAD auth refresh.
output "kube_config_raw" {
  description = "Raw kubeconfig for the cluster. Prefer `az aks get-credentials` over consuming this directly."
  value       = azurerm_kubernetes_cluster.this.kube_config_raw
  sensitive   = true
}
