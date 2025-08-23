# My-lab IoT Platform - Terraform Setup

## 📁 Files Created
- `main.tf` - Main Terraform configuration (resources)
- `variables.tf` - Variable definitions
- `outputs.tf` - Output definitions
- `terraform.tfvars.example` - Example configuration
- `.gitignore` - Git ignore rules

## 🚀 Quick Start

### 1. Prerequisites
- Azure CLI installed and logged in
- Terraform installed (version >= 1.0)

### 2. Configure
```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit configuration (optional)
nano terraform.tfvars
```

### 3. Deploy
```bash
# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply configuration
terraform apply
```

### 4. Get Outputs
```bash
# View all outputs
terraform output

# Get specific values
terraform output iot_hub_name
terraform output cosmos_db_endpoint
```

## 🧹 Cleanup
```bash
# Destroy all resources
terraform destroy
```

## 📊 Resources Created
- **Resource Group**: `my-lab-iot-rg`
- **IoT Hub**: `mylab-iothub-xxxxxx`
- **Cosmos DB**: `mylab-cosmos-xxxxxx`
- **Database**: `iot-data`
- **Container**: `devices`

## 💰 Cost Estimate
- IoT Hub S1: ~$25/month
- Cosmos DB Serverless: Pay per request
- Total: ~$30-50/month for lab use
