# IoT Application - Node.js Microservice

## Overview

This directory contains the Node.js application and Kubernetes deployment manifests for the IoT platform. The application provides RESTful APIs for device management, telemetry processing, and health monitoring.

## Application Architecture

The application is built as a microservice that:
- Connects to Azure IoT Hub for device management
- Stores telemetry data in Azure Cosmos DB
- Provides RESTful APIs for external access
- Runs in Kubernetes with auto-scaling capabilities

## Directory Structure

```
App/
├── k8s/                    # Kubernetes manifests
│   ├── deployment-final.yaml
│   ├── service-final.yaml
│   └── hpa.yaml
├── deploy-with-hpa.ps1     # Deployment script
└── README.md
```

## Application Features

### Core Functionality
- Device registration and management
- Telemetry data processing
- Health monitoring and status reporting
- RESTful API endpoints
- Secure secrets management

### API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| / | GET | Application status and information |
| /health | GET | Health check endpoint |
| /devices | GET | List registered devices |
| /telemetry | POST | Submit telemetry data |

### Environment Variables

| Variable | Description | Source |
|----------|-------------|--------|
| NODE_ENV | Application environment | Kubernetes config |
| PORT | Application port | Kubernetes config |
| IOT_HUB_CONNECTION_STRING | IoT Hub connection | Key Vault secret |
| COSMOS_DB_ENDPOINT | Cosmos DB endpoint | Key Vault secret |
| COSMOS_DB_KEY | Cosmos DB access key | Key Vault secret |
| COSMOS_DB_NAME | Database name | Key Vault secret |

## Deployment

### Prerequisites

- Kubernetes cluster (AKS) deployed
- kubectl configured
- Azure CLI authenticated
- Key Vault with required secrets

### Quick Deployment

1. **Deploy with HPA (Recommended)**
```bash
./deploy-with-hpa.ps1
```

2. **Manual Deployment**
```bash
# Create secrets
kubectl apply -f k8s/secrets.yaml

# Deploy application
kubectl apply -f k8s/deployment-final.yaml
kubectl apply -f k8s/service-final.yaml

# Deploy HPA
kubectl apply -f k8s/hpa.yaml
```

### Deployment Components

#### Deployment Configuration
- **Image**: node:18-alpine
- **Replicas**: 2 (managed by HPA)
- **Resources**: 256Mi memory, 250m CPU (requests)
- **Health Checks**: Liveness and readiness probes

#### Service Configuration
- **Type**: LoadBalancer
- **Port**: 80 (external) → 3000 (internal)
- **Protocol**: TCP

#### HPA Configuration
- **Min Replicas**: 2
- **Max Replicas**: 10
- **CPU Target**: 70%
- **Memory Target**: 80%
- **Scale Up**: Aggressive (15s)
- **Scale Down**: Conservative (60s)

## Configuration

### Resource Limits

| Resource | Request | Limit |
|----------|---------|-------|
| CPU | 250m | 500m |
| Memory | 256Mi | 512Mi |

### Health Check Configuration

#### Liveness Probe
- **Path**: /
- **Port**: 3000
- **Initial Delay**: 30s
- **Period**: 10s
- **Timeout**: 5s
- **Failure Threshold**: 3

#### Readiness Probe
- **Path**: /
- **Port**: 3000
- **Initial Delay**: 10s
- **Period**: 5s
- **Timeout**: 3s
- **Failure Threshold**: 3

## Monitoring

### Application Metrics
- HTTP request/response times
- Error rates and status codes
- Resource utilization (CPU, memory)
- Custom business metrics

### Health Monitoring
- Application health status
- Service connectivity
- Database connection status
- IoT Hub connectivity

## Scaling

### Auto-scaling Triggers
- CPU utilization above 70%
- Memory utilization above 80%
- Custom metrics (if configured)

### Scaling Behavior
- **Scale Up**: Immediate response to increased load
- **Scale Down**: Gradual reduction to prevent thrashing
- **Stabilization**: Prevents rapid scaling oscillations

## Security

### Secrets Management
- All sensitive data stored in Azure Key Vault
- Kubernetes secrets created from Key Vault
- No hardcoded credentials in application

### Network Security
- Private endpoints for Azure services
- Network Security Groups for traffic filtering
- TLS encryption for all communications

### Access Control
- Managed identities for Azure service access
- Role-based access control (RBAC)
- Least privilege principle

## Troubleshooting

### Common Issues

1. **Application Not Starting**
   - Check resource limits and requests
   - Verify environment variables
   - Review application logs

2. **HPA Not Scaling**
   - Verify metrics server is enabled
   - Check resource requests are set
   - Review HPA configuration

3. **Service Not Accessible**
   - Check LoadBalancer service status
   - Verify pod health and readiness
   - Review network policies

### Debugging Commands

```bash
# Check pod status
kubectl get pods -l app=iot-app-final

# View application logs
kubectl logs -l app=iot-app-final

# Check service status
kubectl get services -l app=iot-app-final

# Check HPA status
kubectl get hpa iot-app-hpa
kubectl describe hpa iot-app-hpa

# Test application health
curl -f http://20.232.227.127/health

# Check resource usage
kubectl top pods -l app=iot-app-final
```

### Log Analysis

```bash
# View recent logs
kubectl logs -l app=iot-app-final --tail=100

# Follow logs in real-time
kubectl logs -l app=iot-app-final -f

# View logs from specific pod
kubectl logs <pod-name>
```

## Performance

### Optimization Tips
- Monitor resource usage and adjust limits
- Implement connection pooling for databases
- Use caching for frequently accessed data
- Optimize application code for Node.js

### Best Practices
- Implement proper error handling
- Use structured logging
- Monitor application metrics
- Regular performance testing

## Development

### Local Development
- Use Docker for local testing
- Implement proper environment configuration
- Use local Key Vault emulator for testing

### Testing
- Unit tests for business logic
- Integration tests for API endpoints
- Load testing for performance validation

## Support

For application-related issues, check the logs and monitoring data, or create an issue in the repository.
