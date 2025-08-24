# =============================================================================
# SECURITY CONFIGURATION - KEY VAULT & MANAGED IDENTITIES
# =============================================================================

# =============================================================================
# MANAGED IDENTITIES
# =============================================================================

# Managed Identity for IoT Hub
resource "azurerm_user_assigned_identity" "iot_hub" {
  name                = "${local.iot_hub_name}-identity"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = local.common_tags
}

# Managed Identity for AKS Cluster
resource "azurerm_user_assigned_identity" "aks" {
  name                = "${local.aks_name}-identity"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = local.common_tags
}

# Managed Identity for Application
resource "azurerm_user_assigned_identity" "app" {
  name                = "${var.project_name}-app-identity${local.env_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = local.common_tags
}

# =============================================================================
# KEY VAULT
# =============================================================================

# Key Vault Subnet (for private endpoints)
resource "azurerm_subnet" "keyvault_subnet" {
  count                = var.enable_private_endpoints ? 1 : 0
  name                 = "keyvault-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.auro_vpc.name
  address_prefixes     = local.keyvault_subnet_prefix
}

# Key Vault
resource "azurerm_key_vault" "main" {
  name                        = "${var.project_name}-kv${local.env_suffix}"
  location                    = azurerm_resource_group.main.location
  resource_group_name         = azurerm_resource_group.main.name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = var.environment == "prod" ? true : false
  sku_name                    = "standard"
  tags                        = local.common_tags

  # Network Rules
  dynamic "network_acls" {
    for_each = var.enable_private_endpoints ? [1] : []
    content {
      default_action = "Deny"
      bypass         = "AzureServices"
    }
  }

  # Access Policies
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    key_permissions = [
      "Get", "List", "Create", "Delete", "Update", "Import", "Backup", "Restore", "Recover"
    ]

    secret_permissions = [
      "Get", "List", "Set", "Delete", "Backup", "Restore", "Recover"
    ]

    certificate_permissions = [
      "Get", "List", "Create", "Delete", "Update", "Import", "Backup", "Restore", "Recover"
    ]
  }

  # IoT Hub Identity Access
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_user_assigned_identity.iot_hub.principal_id

    secret_permissions = [
      "Get", "List"
    ]

    key_permissions = [
      "Get", "List"
    ]
  }

  # AKS Identity Access
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_user_assigned_identity.aks.principal_id

    secret_permissions = [
      "Get", "List"
    ]

    key_permissions = [
      "Get", "List"
    ]
  }

  # App Identity Access
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_user_assigned_identity.app.principal_id

    secret_permissions = [
      "Get", "List"
    ]

    key_permissions = [
      "Get", "List"
    ]
  }
}

# Key Vault Private Endpoint
resource "azurerm_private_endpoint" "keyvault" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "${azurerm_key_vault.main.name}-pe"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.keyvault_subnet[0].id
  tags                = local.common_tags

  private_service_connection {
    name                           = "${azurerm_key_vault.main.name}-psc"
    private_connection_resource_id = azurerm_key_vault.main.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "keyvault-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.keyvault[0].id]
  }
}

# Private DNS Zone for Key Vault
resource "azurerm_private_dns_zone" "keyvault" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags
}

# Link Private DNS Zone to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "keyvault" {
  count                 = var.enable_private_endpoints ? 1 : 0
  name                  = "${azurerm_private_dns_zone.keyvault[0].name}-link"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.keyvault[0].name
  virtual_network_id    = azurerm_virtual_network.auro_vpc.id
  tags                  = local.common_tags
}

# =============================================================================
# SECRETS IN KEY VAULT
# =============================================================================

# IoT Hub Connection String Secret
resource "azurerm_key_vault_secret" "iot_hub_connection_string" {
  name         = "iot-hub-connection-string"
  value        = azurerm_iothub_shared_access_policy.main.primary_connection_string
  key_vault_id = azurerm_key_vault.main.id
  tags         = local.common_tags
}

# Cosmos DB Connection String Secret
resource "azurerm_key_vault_secret" "cosmos_db_connection_string" {
  name         = "cosmos-db-connection-string"
  value        = "AccountEndpoint=${azurerm_cosmosdb_account.main.endpoint};AccountKey=${azurerm_cosmosdb_account.main.primary_key};"
  key_vault_id = azurerm_key_vault.main.id
  tags         = local.common_tags
}

# Cosmos DB Endpoint Secret
resource "azurerm_key_vault_secret" "cosmos_db_endpoint" {
  name         = "cosmos-db-endpoint"
  value        = azurerm_cosmosdb_account.main.endpoint
  key_vault_id = azurerm_key_vault.main.id
  tags         = local.common_tags
}

# Cosmos DB Key Secret
resource "azurerm_key_vault_secret" "cosmos_db_key" {
  name         = "cosmos-db-key"
  value        = azurerm_cosmosdb_account.main.primary_key
  key_vault_id = azurerm_key_vault.main.id
  tags         = local.common_tags
}

# Application Database Name Secret
resource "azurerm_key_vault_secret" "cosmos_db_name" {
  name         = "cosmos-db-name"
  value        = azurerm_cosmosdb_sql_database.main.name
  key_vault_id = azurerm_key_vault.main.id
  tags         = local.common_tags
}

# =============================================================================
# SECURITY POLICIES
# =============================================================================

# Key Vault Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "keyvault" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "${azurerm_key_vault.main.name}-diag"
  target_resource_id         = azurerm_key_vault.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aks[0].id

  log {
    category = "AuditEvent"
    enabled  = true

    retention_policy {
      enabled = true
      days    = 30
    }
  }

  metric {
    category = "AllMetrics"
    enabled  = true

    retention_policy {
      enabled = true
      days    = 30
    }
  }
}

# =============================================================================
# ROLE ASSIGNMENTS
# =============================================================================

# Assign IoT Hub Identity to IoT Hub
resource "azurerm_role_assignment" "iot_hub_identity" {
  scope                = azurerm_iothub.main.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.iot_hub.principal_id
}

# Assign AKS Identity to AKS Cluster
resource "azurerm_role_assignment" "aks_identity" {
  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.aks.principal_id
}

# Assign App Identity to Cosmos DB
resource "azurerm_role_assignment" "app_cosmos" {
  scope                = azurerm_cosmosdb_account.main.id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# Assign App Identity to Key Vault
resource "azurerm_role_assignment" "app_keyvault" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# =============================================================================
# DATA SOURCES
# =============================================================================

# Current Azure Client Configuration
data "azurerm_client_config" "current" {}
