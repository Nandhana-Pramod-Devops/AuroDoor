# Outputs for My-lab IoT Platform

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "iot_hub_name" {
  description = "Name of the IoT Hub"
  value       = azurerm_iothub.main.name
}

output "iot_hub_hostname" {
  description = "Hostname of the IoT Hub"
  value       = azurerm_iothub.main.hostname
}

output "iot_hub_connection_string" {
  description = "IoT Hub connection string"
  value       = "HostName=${azurerm_iothub.main.hostname};SharedAccessKeyName=iothubowner;SharedAccessKey=${azurerm_iothub.main.shared_access_policy[0].primary_key}"
  sensitive   = true
}

output "cosmos_db_account_name" {
  description = "Name of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.main.name
}

output "cosmos_db_endpoint" {
  description = "Endpoint of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.main.endpoint
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.auro_vpc.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.auro_vpc.id
}

output "iot_subnet_id" {
  description = "ID of the IoT Hub subnet"
  value       = azurerm_subnet.iot_subnet.id
}

output "app_subnet_id" {
  description = "ID of the application subnet"
  value       = azurerm_subnet.app_subnet.id
}

# =============================================================================
# AKS OUTPUTS
# =============================================================================

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.id
}

output "aks_kube_config" {
  description = "Kubeconfig for the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}

output "aks_host" {
  description = "AKS cluster host"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].host
  sensitive   = true
}

output "aks_username" {
  description = "AKS cluster username"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].username
  sensitive   = true
}

output "aks_password" {
  description = "AKS cluster password"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].password
  sensitive   = true
}

output "aks_client_certificate" {
  description = "AKS cluster client certificate"
  value       = base64decode(azurerm_kubernetes_cluster.main.kube_config[0].client_certificate)
  sensitive   = true
}

output "aks_client_key" {
  description = "AKS cluster client key"
  value       = base64decode(azurerm_kubernetes_cluster.main.kube_config[0].client_key)
  sensitive   = true
}

output "aks_cluster_ca_certificate" {
  description = "AKS cluster CA certificate"
  value       = base64decode(azurerm_kubernetes_cluster.main.kube_config[0].cluster_ca_certificate)
  sensitive   = true
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = azurerm_subnet.aks_subnet.id
}

output "container_registry_name" {
  description = "Name of the Azure Container Registry"
  value       = var.enable_container_registry ? azurerm_container_registry.main[0].name : null
}

output "container_registry_login_server" {
  description = "Login server of the Azure Container Registry"
  value       = var.enable_container_registry ? azurerm_container_registry.main[0].login_server : null
}

# =============================================================================
# SECURITY OUTPUTS
# =============================================================================

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.main.name
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "iot_hub_identity_id" {
  description = "ID of the IoT Hub managed identity"
  value       = azurerm_user_assigned_identity.iot_hub.id
}

output "iot_hub_identity_principal_id" {
  description = "Principal ID of the IoT Hub managed identity"
  value       = azurerm_user_assigned_identity.iot_hub.principal_id
}

output "aks_identity_id" {
  description = "ID of the AKS managed identity"
  value       = azurerm_user_assigned_identity.aks.id
}

output "aks_identity_principal_id" {
  description = "Principal ID of the AKS managed identity"
  value       = azurerm_user_assigned_identity.aks.principal_id
}

output "app_identity_id" {
  description = "ID of the application managed identity"
  value       = azurerm_user_assigned_identity.app.id
}

output "app_identity_principal_id" {
  description = "Principal ID of the application managed identity"
  value       = azurerm_user_assigned_identity.app.principal_id
}

output "key_vault_secret_names" {
  description = "Names of secrets stored in Key Vault"
  value = [
    azurerm_key_vault_secret.iot_hub_connection_string.name,
    azurerm_key_vault_secret.cosmos_db_connection_string.name,
    azurerm_key_vault_secret.cosmos_db_endpoint.name,
    azurerm_key_vault_secret.cosmos_db_key.name,
    azurerm_key_vault_secret.cosmos_db_name.name
  ]
}
