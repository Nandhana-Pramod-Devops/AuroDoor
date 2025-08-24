# Variables for My-lab IoT Platform - Multi-Environment Support

# =============================================================================
# ENVIRONMENT CONFIGURATION
# =============================================================================

variable "environment" {
  description = "Environment name (dev, stage, prod)"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Environment must be one of: dev, stage, prod."
  }
}

variable "project_name" {
  description = "Project name prefix for resources"
  type        = string
  default     = "auro"
}

# =============================================================================
# RESOURCE NAMING
# =============================================================================

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

# =============================================================================
# NETWORKING CONFIGURATION
# =============================================================================

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = null
}

variable "iot_subnet_prefix" {
  description = "Address prefix for IoT Hub subnet"
  type        = list(string)
  default     = null
}

variable "app_subnet_prefix" {
  description = "Address prefix for application subnet"
  type        = list(string)
  default     = null
}

# =============================================================================
# IOT HUB CONFIGURATION
# =============================================================================

variable "iot_hub_sku" {
  description = "IoT Hub SKU"
  type        = string
  default     = null
  validation {
    condition     = contains(["F1", "S1", "S2", "S3"], var.iot_hub_sku)
    error_message = "IoT Hub SKU must be one of: F1, S1, S2, S3."
  }
}

variable "iot_hub_capacity" {
  description = "IoT Hub capacity units"
  type        = number
  default     = null
  validation {
    condition     = var.iot_hub_capacity >= 1 && var.iot_hub_capacity <= 10
    error_message = "IoT Hub capacity must be between 1 and 10."
  }
}

# =============================================================================
# COSMOS DB CONFIGURATION
# =============================================================================

variable "cosmos_db_consistency_level" {
  description = "Cosmos DB consistency level"
  type        = string
  default     = "Session"
  validation {
    condition     = contains(["Eventual", "ConsistentPrefix", "Session", "BoundedStaleness", "Strong"], var.cosmos_db_consistency_level)
    error_message = "Consistency level must be one of: Eventual, ConsistentPrefix, Session, BoundedStaleness, Strong."
  }
}

variable "cosmos_db_enable_serverless" {
  description = "Enable serverless mode for Cosmos DB"
  type        = bool
  default     = true
}

# =============================================================================
# AKS CONFIGURATION
# =============================================================================

variable "kubernetes_version" {
  description = "Kubernetes version for AKS cluster"
  type        = string
  default     = "1.28.5"
}

variable "enable_container_registry" {
  description = "Enable Azure Container Registry"
  type        = bool
  default     = true
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

variable "enable_private_endpoints" {
  description = "Enable private endpoints for secure connectivity"
  type        = bool
  default     = false
}

variable "enable_diagnostic_settings" {
  description = "Enable diagnostic settings for monitoring"
  type        = bool
  default     = true
}

# =============================================================================
# TAGS
# =============================================================================

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# =============================================================================
# LOCAL VALUES (Computed from variables)
# =============================================================================

locals {
  # Environment-specific naming
  env_suffix = var.environment == "prod" ? "" : "-${var.environment}"
  
  # Resource naming
  resource_group_name = var.resource_group_name != null ? var.resource_group_name : "${var.project_name}-iot-rg${local.env_suffix}"
  vnet_name           = "${var.project_name}-vpc${local.env_suffix}"
  iot_hub_name        = "${var.project_name}-iothub${local.env_suffix}"
  cosmos_db_name      = "${var.project_name}-cosmos${local.env_suffix}"
  
  # Network configuration with environment-specific ranges
  vnet_address_space = var.vnet_address_space != null ? var.vnet_address_space : [
    var.environment == "dev"   ? "10.100.0.0/16" :
    var.environment == "stage" ? "10.200.0.0/16" :
    "10.300.0.0/16"  # prod
  ]
  
  iot_subnet_prefix = var.iot_subnet_prefix != null ? var.iot_subnet_prefix : [
    var.environment == "dev"   ? "10.100.10.0/24" :
    var.environment == "stage" ? "10.200.10.0/24" :
    "10.300.10.0/24"  # prod
  ]
  
  app_subnet_prefix = var.app_subnet_prefix != null ? var.app_subnet_prefix : [
    var.environment == "dev"   ? "10.100.20.0/24" :
    var.environment == "stage" ? "10.200.20.0/24" :
    "10.300.20.0/24"  # prod
  ]
  
  # AKS subnet configuration
  aks_subnet_prefix = [
    var.environment == "dev"   ? "10.100.30.0/24" :
    var.environment == "stage" ? "10.200.30.0/24" :
    "10.300.30.0/24"  # prod
  ]
  
  # Key Vault subnet configuration
  keyvault_subnet_prefix = [
    var.environment == "dev"   ? "10.100.40.0/24" :
    var.environment == "stage" ? "10.200.40.0/24" :
    "10.300.40.0/24"  # prod
  ]
  
  # IoT Hub configuration
  iot_hub_sku = var.iot_hub_sku != null ? var.iot_hub_sku : "F1"  # Free tier for all environments
  
  iot_hub_capacity = var.iot_hub_capacity != null ? var.iot_hub_capacity : 1  # 1 unit for all environments
  
  # AKS configuration
  aks_name = "${var.project_name}-aks${local.env_suffix}"
  
  # AKS VM size based on environment
  aks_vm_size = var.environment == "dev" ? "Standard_B2s" : (
    var.environment == "stage" ? "Standard_D2s_v3" : "Standard_D4s_v3"
  )
  
  # AKS node count based on environment
  aks_node_count = var.environment == "dev" ? 1 : (
    var.environment == "stage" ? 2 : 3
  )
  
  aks_user_node_count = var.environment == "dev" ? 1 : (
    var.environment == "stage" ? 2 : 3
  )
  
  # Environment-specific tags
  common_tags = merge(var.tags, {
    Environment = var.environment
    Project     = "auro-iot-platform"
    Owner       = "devops-team"
    CostCenter  = var.environment
    ManagedBy   = "terraform"
  })
}
