variable "resource_group_name" {
  description = "Name of the resource group that will hold the cluster and its networking."
  type        = string
  default     = "rg-aks-cluster"
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "westeurope"
}

variable "cluster_name" {
  description = "Name of the AKS cluster."
  type        = string
  default     = "aks-cluster"
}

variable "dns_prefix" {
  description = "DNS prefix for the cluster's API server FQDN."
  type        = string
  default     = "aks-cluster"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the control plane and default node pool."
  type        = string
  default     = "1.31"
}

variable "vnet_address_space" {
  description = "Address space for the cluster VNet."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "aks_subnet_address_prefix" {
  description = "Address prefix for the AKS node subnet."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "appgw_subnet_address_prefix" {
  description = "Address prefix reserved for a future Application Gateway subnet. Not consumed by this stack today."
  type        = list(string)
  default     = ["10.20.2.0/24"]
}

variable "system_node_count" {
  description = "Fixed node count for the default system pool. Autoscaling can be added later if churn on this pool becomes a problem."
  type        = number
  default     = 3
}

variable "system_node_vm_size" {
  description = "VM size for the system node pool."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "user_node_min_count" {
  description = "Minimum node count for the autoscaled user pool."
  type        = number
  default     = 2
}

variable "user_node_max_count" {
  description = "Maximum node count for the autoscaled user pool."
  type        = number
  default     = 6
}

variable "user_node_vm_size" {
  description = "VM size for the user (workload) node pool."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "acr_name" {
  description = "Globally unique ACR name (5-50 alphanumeric characters, no dashes). No default since it must be unique per deployment."
  type        = string
}

variable "acr_sku" {
  description = "ACR SKU."
  type        = string
  default     = "Standard"
}

variable "log_analytics_sku" {
  description = "SKU for the Log Analytics workspace backing Container Insights."
  type        = string
  default     = "PerGB2018"
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
    workload    = "aks-cluster"
  }
}
