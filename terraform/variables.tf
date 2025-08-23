# Variables for My-lab IoT Platform

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "my-lab-iot-rg"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "project_name" {
  description = "Project name prefix for resources"
  type        = string
  default     = "mylab"
}

variable "iot_hub_sku" {
  description = "IoT Hub SKU"
  type        = string
  default     = "S1"
  validation {
    condition     = contains(["F1", "S1", "S2", "S3"], var.iot_hub_sku)
    error_message = "IoT Hub SKU must be one of: F1, S1, S2, S3."
  }
}

variable "iot_hub_capacity" {
  description = "IoT Hub capacity units"
  type        = number
  default     = 1
  validation {
    condition     = var.iot_hub_capacity >= 1 && var.iot_hub_capacity <= 10
    error_message = "IoT Hub capacity must be between 1 and 10."
  }
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "lab"
    Project     = "iot-platform"
    Owner       = "dev"
  }
}
