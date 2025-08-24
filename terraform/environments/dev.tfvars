# Development Environment Configuration
# Low cost, minimal resources for development and testing

environment = "dev"
location    = "eastus"

# Development-specific overrides
iot_hub_sku      = "F1"  # Free tier for development
iot_hub_capacity = 1

# Enable serverless for cost optimization
cosmos_db_enable_serverless = true

# Disable expensive features for dev
enable_private_endpoints = false
enable_diagnostic_settings = false
enable_container_registry = false

# Security configuration for development
# Note: Key Vault is enabled but with public access for development

# Additional tags for development
tags = {
  Purpose     = "development"
  Team        = "dev-team"
  AutoShutdown = "true"
}
