# My-lab IoT Platform - Basic Infrastructure
terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Configure Azure Provider
provider "azurerm" {
  features {}
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}

# Custom VPC (Virtual Network)
resource "azurerm_virtual_network" "auro_vpc" {
  name                = local.vnet_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  address_space       = local.vnet_address_space
  tags                = local.common_tags
}

# IoT Hub Subnet
resource "azurerm_subnet" "iot_subnet" {
  name                 = "iot-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.auro_vpc.name
  address_prefixes     = local.iot_subnet_prefix
}

# Application Subnet (for future Node.js app)
resource "azurerm_subnet" "app_subnet" {
  name                 = "app-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.auro_vpc.name
  address_prefixes     = local.app_subnet_prefix
}

# Network Security Group for IoT Hub
resource "azurerm_network_security_group" "iot_nsg" {
  name                = "iot-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  security_rule {
    name                       = "HTTPS"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AMQP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5671"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "MQTT"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8883"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "MQTT-WebSocket"
    priority                   = 1004
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Associate NSG with IoT subnet
resource "azurerm_subnet_network_security_group_association" "iot" {
  subnet_id                 = azurerm_subnet.iot_subnet.id
  network_security_group_id = azurerm_network_security_group.iot_nsg.id
}

# IoT Hub
resource "azurerm_iothub" "main" {
  name                = "${local.iot_hub_name}-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = local.common_tags

  sku {
    name     = local.iot_hub_sku
    capacity = local.iot_hub_capacity
  }
}

# IoT Hub Shared Access Policy (commented out - already created by IoT Hub)
# resource "azurerm_iothub_shared_access_policy" "main" {
#   name                = "iothubowner"
#   resource_group_name = azurerm_resource_group.main.name
#   iothub_name         = azurerm_iothub.main.name
#   registry_read        = true
#   registry_write       = true
#   service_connect      = true
#   device_connect       = true
# }

# Cosmos DB Account
resource "azurerm_cosmosdb_account" "main" {
  name                = "${local.cosmos_db_name}-${random_string.suffix.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"
  tags                = local.common_tags

  consistency_policy {
    consistency_level = var.cosmos_db_consistency_level
  }

  geo_location {
    location          = azurerm_resource_group.main.location
    failover_priority = 0
  }

  dynamic "capabilities" {
    for_each = var.cosmos_db_enable_serverless ? [1] : []
    content {
      name = "EnableServerless"
    }
  }
}

# Cosmos DB Database
resource "azurerm_cosmosdb_sql_database" "main" {
  name                = "iot-data"
  resource_group_name = azurerm_cosmosdb_account.main.resource_group_name
  account_name        = azurerm_cosmosdb_account.main.name
}

# Cosmos DB Container for devices
resource "azurerm_cosmosdb_sql_container" "devices" {
  name                  = "devices"
  resource_group_name   = azurerm_cosmosdb_account.main.resource_group_name
  account_name          = azurerm_cosmosdb_account.main.name
  database_name         = azurerm_cosmosdb_sql_database.main.name
  partition_key_paths   = ["/deviceId"]
}

# Random string for unique naming
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}
