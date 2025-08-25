# IoT Platform Infrastructure - AuroDoor Project

## Overview

This repository contains the complete infrastructure and application code for the AuroDoor IoT platform, built on Microsoft Azure using Infrastructure as Code principles.

## Architecture

The platform consists of the following core components:

- **Azure IoT Hub**: Device messaging and provisioning (Free Tier)
- **Azure Cosmos DB**: Global, scalable database (Serverless)
- **Azure Kubernetes Service**: Container orchestration
- **Azure Key Vault**: Secrets management
- **Custom Virtual Network**: Network isolation and security

## Project Structure

```
My-lab/
├── terraform/           # Infrastructure as Code
│   ├── main.tf         # Core resources
│   ├── variables.tf    # Environment variables
│   ├── outputs.tf      # Output values
│   ├── security.tf     # Security resources
│   ├── aks.tf         # Kubernetes cluster
│   └── terraform.tfvars.example
├── App/                # Application code
│   ├── k8s/           # Kubernetes manifests
│   │   ├── deployment-final.yaml
│   │   ├── service-final.yaml
│   │   └── hpa.yaml
│   └── deploy-with-hpa.ps1
└── README.md
```

## Prerequisites

- Azure CLI
- Terraform
- kubectl
- PowerShell (for deployment scripts)

## Quick Start

### 1. Azure Authentication
```bash
az login
az account set --subscription "your-subscription-id"
```

### 2. Deploy Infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. Deploy Application
```bash
cd App
./deploy-with-hpa.ps1
```

### 4. Verify Deployment
```bash
kubectl get pods
kubectl get services
kubectl get hpa
```

## Configuration

### Environment Variables
- `environment`: dev, stage, prod
- `location`: Azure region
- `kubernetes_version`: AKS version

### Auto-scaling Configuration
- Min replicas: 2
- Max replicas: 10
- CPU target: 70%
- Memory target: 80%

## Security Features

- Private endpoints for secure communication
- Network Security Groups for traffic filtering
- Managed identities for authentication
- Key Vault integration for secrets
- Role-based access control (RBAC)

## Monitoring

- Azure Monitor integration
- Application Insights
- Log Analytics workspace
- Custom metrics and alerts

## Cost Optimization

- IoT Hub Free Tier (500 devices, 8,000 messages/day)
- Cosmos DB Serverless (pay-per-request)
- Auto-scaling AKS (scale down during low usage)

## Deployment Strategy

### Environment Promotion
Development → Staging → Production

### Rollback Approach
Blue-green deployment with instant rollback capability

### Database Migration
Zero-downtime migrations with schema evolution

## Troubleshooting

### Common Issues
1. Terraform errors: Verify Azure CLI login and subscription
2. AKS deployment fails: Check node pool configuration
3. HPA not working: Ensure metrics server is enabled
4. Application not accessible: Verify LoadBalancer service

### Useful Commands
```bash
# Check deployment status
kubectl get all

# View application logs
kubectl logs -l app=iot-app-final

# Check HPA metrics
kubectl describe hpa iot-app-hpa

# Test application health
curl -f http://20.232.227.127/health
```

## API Endpoints

- Health Check: GET /health
- Device Management: GET /devices
- Telemetry: POST /telemetry
- Application: http://20.232.227.127

## Contributing

1. Create feature branch
2. Make changes
3. Test in development environment
4. Submit pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please create an issue in the repository.
