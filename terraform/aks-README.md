# 🚢 AKS Cluster Configuration

This document describes the Azure Kubernetes Service (AKS) cluster configuration for the Auro IoT Platform.

## 🏗️ Architecture Overview

```
Auro VPC (10.100.0.0/16)
├── IoT Subnet (10.100.10.0/24)     # IoT Hub
├── App Subnet (10.100.20.0/24)     # Future applications
└── AKS Subnet (10.100.30.0/24)     # Kubernetes nodes
    ├── System Pool (1-3 nodes)
    └── User Pool (1-5 nodes)
```

## 🔧 AKS Configuration

### **Network Profile**
- **Network Plugin**: Azure CNI
- **Network Policy**: Azure
- **Service CIDR**: 10.0.0.0/16
- **DNS Service IP**: 10.0.0.10
- **Docker Bridge**: 172.17.0.1/16
- **Outbound Type**: LoadBalancer

### **Node Pools**

#### **System Pool**
- **Purpose**: System pods (kube-system, monitoring, etc.)
- **VM Size**: Environment-specific
- **Node Count**: 1-3 (auto-scaling)
- **Auto-scaling**: Enabled

#### **User Pool**
- **Purpose**: Application workloads
- **VM Size**: Environment-specific
- **Node Count**: 1-5 (auto-scaling)
- **Taints**: `node-type=user:NoSchedule`
- **Labels**: `node-type=user`, `environment=<env>`

## 🌍 Environment-Specific Configuration

| Environment | VM Size | System Nodes | User Nodes | Container Registry |
|-------------|---------|--------------|------------|-------------------|
| **Dev** | Standard_B2s | 1-3 | 1-5 | ❌ Disabled |
| **Stage** | Standard_D2s_v3 | 1-3 | 1-5 | ✅ Enabled |
| **Prod** | Standard_D4s_v3 | 1-3 | 1-5 | ✅ Enabled |

## 🔒 Security Features

### **Network Security Group Rules**
- **Kubernetes API**: Port 443
- **SSH**: Port 22 (for debugging)
- **HTTP**: Port 80
- **HTTPS**: Port 443
- **NodePort Range**: 30000-32767

### **Identity & Access**
- **Cluster Identity**: SystemAssigned
- **RBAC**: Enabled
- **ACR Integration**: Automatic (when enabled)

### **Monitoring**
- **Log Analytics**: Environment-dependent
- **OMS Agent**: Environment-dependent
- **Retention**: 30 days

## 🚀 Deployment

### **Prerequisites**
```bash
# Install kubectl
az aks install-cli

# Install Azure CLI
az extension add --name aks-preview
```

### **Deploy AKS**
```bash
# Deploy to development
terraform apply -var-file="environments/dev.tfvars"

# Deploy to staging
terraform apply -var-file="environments/stage.tfvars"

# Deploy to production
terraform apply -var-file="environments/prod.tfvars"
```

### **Connect to Cluster**
```bash
# Get credentials
az aks get-credentials --resource-group auro-iot-rg-dev --name auro-aks-dev

# Verify connection
kubectl get nodes
kubectl get pods --all-namespaces
```

## 📦 Container Registry Integration

### **Azure Container Registry (ACR)**
- **SKU**: Basic (dev/stage) or Standard (prod)
- **Admin Access**: Enabled
- **AKS Integration**: Automatic pull permissions

### **Deploy Application**
```bash
# Build and push image
docker build -t auroacr.azurecr.io/iot-app:v1 .
docker push auroacr.azurecr.io/iot-app:v1

# Deploy to AKS
kubectl apply -f k8s/deployment.yaml
```

## 🔄 Auto-scaling

### **Cluster Auto-scaler**
- **Scale Down Delay**: 15 minutes
- **Scale Down Unneeded**: 15 minutes
- **Maintenance Window**: Sunday 00:00-06:00

### **Horizontal Pod Autoscaler (HPA)**
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: iot-app-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: iot-app
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

## 📊 Monitoring & Logging

### **Log Analytics Workspace**
- **SKU**: PerGB2018
- **Retention**: 30 days
- **Data Sources**: AKS cluster logs

### **Key Metrics**
- Node CPU/Memory utilization
- Pod resource usage
- Network traffic
- Storage performance

## 🛠️ Troubleshooting

### **Common Issues**

#### **Node Not Ready**
```bash
# Check node status
kubectl describe node <node-name>

# Check node logs
kubectl logs -n kube-system <node-problem-detector-pod>
```

#### **Pod Scheduling Issues**
```bash
# Check pod events
kubectl describe pod <pod-name>

# Check node resources
kubectl top nodes
```

#### **Network Issues**
```bash
# Check network policies
kubectl get networkpolicies --all-namespaces

# Test connectivity
kubectl run test-pod --image=busybox --rm -it --restart=Never -- nslookup kubernetes.default
```

## 💰 Cost Optimization

### **Development**
- Small VM sizes (B2s)
- Minimal node count
- No container registry
- No monitoring

### **Staging**
- Medium VM sizes (D2s_v3)
- Balanced node count
- Basic container registry
- Basic monitoring

### **Production**
- Larger VM sizes (D4s_v3)
- Higher node count
- Standard container registry
- Full monitoring

