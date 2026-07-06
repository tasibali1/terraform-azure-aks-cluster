# terraform-azure-aks-cluster

Provisions an AKS cluster on Azure CNI with a system/user node pool split, an ACR with pull access wired to the cluster's kubelet identity, and Container Insights via Log Analytics. Also carves out a subnet for an Application Gateway that isn't deployed yet (see Notes).

## Layout

- `main.tf` - resource group, VNet/subnets, Log Analytics workspace, AKS cluster, user node pool
- `acr.tf` - container registry + AcrPull role assignment
- `variables.tf`, `outputs.tf`, `versions.tf`
- `terraform.tfvars.example` - copy to `terraform.tfvars` and fill in

## Usage

```bash
az login   # or set ARM_CLIENT_ID / ARM_CLIENT_SECRET / ARM_TENANT_ID / ARM_SUBSCRIPTION_ID for a service principal

cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars - acr_name in particular must be globally unique

terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

After apply:

```bash
az aks get-credentials -g <resource_group_name> -n <cluster_name>
kubectl get nodes
```

Don't rely on the `kube_config_raw` output for day-to-day access - it doesn't handle AAD token refresh the way `az aks get-credentials` does. It's there mainly so CI can bootstrap a kubeconfig without shelling out to the CLI.

## Prerequisites

- Terraform >= 1.7
- An identity (user or service principal) with Contributor on the target subscription, or scoped permissions on the resource group if it already exists
- If you're using the ACR pull role assignment, that identity also needs `Microsoft.Authorization/roleAssignments/write` at the ACR scope

## Notes

- **Workload identity over pod identity.** This cluster enables `oidc_issuer_enabled` and `workload_identity_enabled` and does not touch AAD Pod Identity anywhere. Pod Identity is retired upstream and shouldn't be used in new clusters - workload identity uses OIDC federation between the cluster's issuer and Entra ID app registrations, no in-cluster identity daemonset required, and it's the path Microsoft actually supports going forward. If you're migrating an older cluster off pod identity, budget time for re-annotating service accounts and updating app registration federated credentials - it's not a flag flip.
- **snet-appgw is unused today.** It's reserved address space for a future Application Gateway Ingress Controller (AGIC) or standalone App Gateway path - see `terraform-azure-appgw-waf` for that piece. Carving out the subnet now avoids a VNet re-plan later; there's no resource attached to it in this repo.
- **System pool has no autoscaling.** It's fixed at `system_node_count` because system/critical-addon pods are predictable and we'd rather not have the control plane scaling nodes for workloads that shouldn't be there anyway. The user pool autoscales between `user_node_min_count` and `user_node_max_count`.
- **ACR admin user is disabled.** Pulls go through the kubelet identity's AcrPull role assignment, not the registry's admin credentials. If some external tool insists on username/password auth against the registry, that's a sign it should be using a service principal or managed identity instead.
- **State.** No backend is configured here - add one (azurerm storage backend, Terraform Cloud, whatever your org uses) before running this against anything real. Local state for a shared cluster is how you end up with two people applying at once and a corrupted lock file.
