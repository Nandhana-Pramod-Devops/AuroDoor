# Production Environment Configuration
# High-performance resources with maximum security and reliability

environment = "prod"
location    = "eastus"

# Production-specific overrides
iot_hub_sku      = "F1"  # Free tier for production
iot_hub_capacity = 1

# Disable serverless for production (provisioned throughput)
cosmos_db_enable_serverless = false

# Enable all security and monitoring features
enable_diagnostic_settings = true
enable_private_endpoints = true
enable_container_registry = true

# Security configuration for production
# Note: Full security with private endpoints and monitoring

# Additional tags for production
tags = {
  Purpose     = "production"
  Team        = "ops-team"
  Environment = "prod"
  Critical    = "true"
}
