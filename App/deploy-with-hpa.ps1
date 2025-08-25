# Deploy IoT Application to AKS with HPA
Write-Host "🚀 Deploying IoT Application to AKS with HPA..." -ForegroundColor Green

# Get secrets from Azure Key Vault
Write-Host "📋 Retrieving secrets from Azure Key Vault..." -ForegroundColor Yellow

$IOT_HUB_CONNECTION_STRING = az keyvault secret show --vault-name mylab-kv-dev --name iot-hub-connection-string --query value -o tsv
$COSMOS_DB_ENDPOINT = az keyvault secret show --vault-name mylab-kv-dev --name cosmos-db-endpoint --query value -o tsv
$COSMOS_DB_KEY = az keyvault secret show --vault-name mylab-kv-dev --name cosmos-db-key --query value -o tsv
$COSMOS_DB_NAME = az keyvault secret show --vault-name mylab-kv-dev --name cosmos-db-name --query value -o tsv

# Base64 encode the secrets
$IOT_HUB_CONNECTION_STRING_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($IOT_HUB_CONNECTION_STRING))
$COSMOS_DB_ENDPOINT_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($COSMOS_DB_ENDPOINT))
$COSMOS_DB_KEY_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($COSMOS_DB_KEY))
$COSMOS_DB_NAME_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($COSMOS_DB_NAME))

# Create Kubernetes secrets
Write-Host "🔐 Creating Kubernetes secrets..." -ForegroundColor Yellow

$secretsYaml = @"
apiVersion: v1
kind: Secret
metadata:
  name: iot-app-secrets
  labels:
    app: iot-app-final
    environment: dev
type: Opaque
data:
  iot-hub-connection-string: $IOT_HUB_CONNECTION_STRING_B64
  cosmos-db-endpoint: $COSMOS_DB_ENDPOINT_B64
  cosmos-db-key: $COSMOS_DB_KEY_B64
  cosmos-db-name: $COSMOS_DB_NAME_B64
"@

$secretsYaml | kubectl apply -f -

# Deploy the application
Write-Host "📦 Deploying application..." -ForegroundColor Yellow
kubectl apply -f k8s/deployment-final.yaml
kubectl apply -f k8s/service-final.yaml

# Deploy HPA
Write-Host "📈 Deploying Horizontal Pod Autoscaler..." -ForegroundColor Yellow
kubectl apply -f k8s/hpa.yaml

# Wait for deployment to be ready
Write-Host "⏳ Waiting for deployment to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment/iot-app-final

# Get the LoadBalancer IP
Write-Host "🌐 Getting LoadBalancer IP..." -ForegroundColor Yellow
$service = kubectl get service iot-app-final-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
Write-Host "✅ Application deployed successfully!" -ForegroundColor Green
Write-Host "🌍 Access your application at: http://$service" -ForegroundColor Cyan

# Show deployment status
Write-Host "📊 Deployment Status:" -ForegroundColor Yellow
kubectl get pods -l app=iot-app-final
kubectl get services -l app=iot-app-final

# Show HPA status
Write-Host "📈 HPA Status:" -ForegroundColor Yellow
kubectl get hpa iot-app-hpa

# Show HPA details
Write-Host "📋 HPA Configuration:" -ForegroundColor Yellow
kubectl describe hpa iot-app-hpa

Write-Host "🎯 HPA Configuration Summary:" -ForegroundColor Green
Write-Host "   • Min Replicas: 2" -ForegroundColor Cyan
Write-Host "   • Max Replicas: 10" -ForegroundColor Cyan
Write-Host "   • CPU Target: 70%" -ForegroundColor Cyan
Write-Host "   • Memory Target: 80%" -ForegroundColor Cyan
Write-Host "   • Scale Up: Aggressive (100% increase, 15s)" -ForegroundColor Cyan
Write-Host "   • Scale Down: Conservative (10% decrease, 60s)" -ForegroundColor Cyan
