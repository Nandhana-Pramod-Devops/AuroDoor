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
  value       = azurerm_iothub_shared_access_policy.main.primary_connection_string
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
