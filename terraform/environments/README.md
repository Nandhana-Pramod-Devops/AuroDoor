#  Multi-Environment Configuration

This directory contains environment-specific configuration files for the Auro IoT Platform.

## Environment Files

### Development (`dev.tfvars`)
- **Purpose**: Development and testing
- **IoT Hub**: F1 (Free tier)
- **Cost**: Minimal (~$0-5/month)
- **Features**: Basic functionality, no monitoring

###  Staging (`stage.tfvars`)
- **Purpose**: Pre-production testing
- **IoT Hub**: F1 (Free tier)
- **Cost**: Minimal (~$0-5/month)
- **Features**: Full functionality with monitoring

###  Production (`prod.tfvars`)
- **Purpose**: Live production environment
- **IoT Hub**: F1 (Free tier)
- **Cost**: Minimal (~$0-5/month)
- **Features**: Maximum security, monitoring, and reliability

## Usage

### Deploy to Development
```bash
terraform apply -var-file="environments/dev.tfvars"
```

### Deploy to Staging
```bash
terraform apply -var-file="environments/stage.tfvars"
```

### Deploy to Production
```bash
terraform apply -var-file="environments/prod.tfvars"
```

##  Resource Naming

Resources are automatically named based on environment:

- **Dev**: `auro-iot-rg-dev`, `auro-vpc-dev`, `auro-iothub-dev-xxxxxx`
- **Stage**: `auro-iot-rg-stage`, `auro-vpc-stage`, `auro-iothub-stage-xxxxxx`
- **Prod**: `auro-iot-rg`, `auro-vpc`, `auro-iothub-xxxxxx` (no suffix)

## Security Features

### Development
- Basic security
- Public endpoints
- No monitoring

### Staging
- Standard security
- Public endpoints
- Basic monitoring

### Production
- Maximum security
- Private endpoints
- Full monitoring and logging
- High availability

## Cost Optimization

- **Dev**: Uses free tier and serverless options
- **Stage**: Uses free tier and serverless options
- **Prod**: Uses free tier with enhanced security features

## Security Features

### **Development**
- Basic Key Vault with public access
- Managed identities for all services
- No private endpoints
- Basic monitoring

### **Staging**
- Key Vault with monitoring
- Managed identities with proper roles
- Public access for testing
- Enhanced monitoring

### **Production**
- Key Vault with private endpoints
- Full RBAC implementation
- Private network access
- Complete audit logging
