# 🏠 My-lab IoT Platform

A complete IoT platform built with Azure services and Node.js microservices for the Senior DevOps Tech Test.

## 📋 Project Overview

This project demonstrates a production-ready IoT platform with:
- **Infrastructure as Code** using Terraform
- **Azure IoT Hub** for device communication
- **Cosmos DB** for data storage
- **Node.js microservices** for business logic
- **Container deployment** ready

## 🏗️ Architecture

```
IoT Devices → IoT Hub → Node.js App → Cosmos DB
                    ↓
              (Message Broker)
                    ↓
              (Business Logic)
```

## 📁 Project Structure

```
My-lab/
├── terraform/                 # Infrastructure as Code
│   ├── main.tf               # Azure resources
│   ├── variables.tf          # Variable definitions
│   ├── outputs.tf            # Output definitions
│   ├── terraform.tfvars.example
│   └── README.md
├── app/                      # Node.js Application (Coming Soon)
├── .gitignore               # Git ignore rules
└── README.md                # This file
```

## 🚀 Quick Start

### Prerequisites
- Azure CLI installed and logged in
- Terraform (version >= 1.0)
- Node.js (version >= 18.0)

### 1. Deploy Infrastructure
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

### 2. Get Connection Information
```bash
terraform output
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
- **Total**: ~$30-50/month for lab use

## 🧹 Cleanup
```bash
cd terraform
terraform destroy
```

## 📝 Development Status

- ✅ **Step 1**: Terraform Infrastructure (Complete)
- 🔄 **Step 2**: Node.js Application (In Progress)
- ⏳ **Step 3**: Database Integration (Pending)
- ⏳ **Step 4**: Device Simulation (Pending)
- ⏳ **Step 5**: Container Deployment (Pending)

## 🔗 Links

- **GitHub Repository**: [Project-AuroDoor](https://github.com/Nandhana-Pramod-Devops/Project-AuroDoor.git)
- **Azure Portal**: [portal.azure.com](https://portal.azure.com)

## 📞 Support

For questions or issues, please refer to the individual component README files or create an issue in the repository.
