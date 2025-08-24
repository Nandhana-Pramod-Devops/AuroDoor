# Staging Environment Configuration
# Standard resources for testing and pre-production validation

environment = "stage"
location    = "eastus"

# Staging-specific overrides
iot_hub_sku      = "F1"  # Free tier for staging
iot_hub_capacity = 1

# Enable serverless for cost optimization
cosmos_db_enable_serverless = true

# Enable monitoring for staging
enable_diagnostic_settings = true
enable_private_endpoints = false
enable_container_registry = true

# Security configuration for staging
# Note: Key Vault with monitoring but public access for testing

# Additional tags for staging
tags = {
  Purpose     = "staging"
  Team        = "qa-team"
  Environment = "stage"
}
