# Infrastructure as Code - Terraform Configuration

## Overview

This directory contains the Terraform configuration files for deploying the complete IoT platform infrastructure on Microsoft Azure. All resources are defined as Infrastructure as Code for consistent, repeatable deployments.

## Files Structure

```
terraform/
├── main.tf              # Core Azure resources
├── variables.tf         # Variable definitions
├── outputs.tf          # Output values
├── security.tf         # Security resources
├── aks.tf             # Kubernetes cluster configuration
├── terraform.tfvars.example
└── README.md
```


## Resources Deployed

### Core Infrastructure
- Resource Group
- Virtual Network with subnets
- Network Security Groups
- Log Analytics Workspace

### IoT Services
- Azure IoT Hub (Free Tier)
- Device Provisioning Service

### Data Storage
- Azure Cosmos DB (SQL API, Serverless)
- Database and container

### Compute & Orchestration
- Azure Kubernetes Service (AKS)
- User node pool
- System node pool

### Security
- Azure Key Vault
- Managed identities
- Private endpoints
- Role assignments

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| environment | Environment name (dev/stage/prod) | dev |
| location | Azure region | eastus2 |
| kubernetes_version | AKS Kubernetes version | 1.33.2 |
| enable_diagnostic_settings | Enable monitoring | true |

### Network Configuration

- Virtual Network: 10.0.0.0/16
- IoT Subnet: 10.0.1.0/24
- App Subnet: 10.0.2.0/24
- Database Subnet: 10.0.3.0/24

## Deployment

### Prerequisites

- Azure CLI installed and authenticated
- Terraform (version >= 1.0)
- Appropriate Azure permissions

### Quick Start

1. **Initialize Terraform**
```bash
terraform init
```

2. **Configure Variables**
```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

3. **Plan Deployment**
```bash
terraform plan
```

4. **Apply Configuration**
```bash
terraform apply
```

5. **Verify Deployment**
```bash
terraform output
```

## Environment Management

### Development Environment
```bash
terraform apply -var-file="dev.tfvars"
```

### Staging Environment
```bash
terraform apply -var-file="stage.tfvars"
```

### Production Environment
```bash
terraform apply -var-file="prod.tfvars"
```

## Output Values

After successful deployment, Terraform outputs the following values:

- Resource group name
- IoT Hub hostname
- Cosmos DB endpoint
- AKS cluster credentials
- Key Vault name
- Load balancer IP

## Security Configuration

### Network Security
- Private endpoints for all services
- Network Security Groups with minimal required rules
- Subnet isolation

### Access Control
- Managed identities for service authentication
- Role-based access control (RBAC)
- Key Vault for secrets management

### Monitoring
- Diagnostic settings for all resources
- Log Analytics workspace integration
- Application Insights setup

## Cost Optimization

### Resource Tiers
- IoT Hub: Free tier (F1)
- Cosmos DB: Serverless mode
- AKS: Basic tier with auto-scaling

### Scaling Configuration
- Auto-scaling enabled for AKS
- Serverless database scales to zero
- Spot instances for non-critical workloads

## Maintenance

### Updates
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### Destroy Resources
```bash
terraform destroy
```

### State Management
```bash
terraform state list
terraform state show azurerm_resource_group.main
```

## Troubleshooting

### Common Issues

1. **Authentication Errors**
   - Verify Azure CLI login
   - Check subscription access
   - Ensure service principal permissions

2. **Resource Creation Failures**
   - Check resource provider registration
   - Verify resource quotas
   - Review naming conventions

3. **Network Configuration**
   - Validate subnet address spaces
   - Check NSG rule conflicts
   - Verify private endpoint configuration

### Useful Commands

```bash
# Check Terraform version
terraform version

# Validate configuration
terraform validate

# Format code
terraform fmt

# Check state
terraform state list

# Import existing resources
terraform import azurerm_resource_group.main /subscriptions/.../resourceGroups/...
```

## Best Practices

- Use consistent naming conventions
- Implement proper tagging strategy
- Separate environments with different state files
- Use remote state storage for team collaboration
- Implement proper access controls
- Regular security reviews and updates

## Support

For infrastructure-related issues, check the Azure documentation or create an issue in the repository.
