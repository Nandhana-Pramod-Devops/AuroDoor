# =============================================================================
# AZURE KUBERNETES SERVICE (AKS) CLUSTER
# =============================================================================

# AKS Subnet for Kubernetes nodes
resource "azurerm_subnet" "aks_subnet" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.auro_vpc.name
  address_prefixes     = local.aks_subnet_prefix
}

# Network Security Group for AKS
resource "azurerm_network_security_group" "aks_nsg" {
  name                = "aks-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  # Allow Kubernetes API Server
  security_rule {
    name                       = "KubernetesAPI"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow SSH to nodes (for debugging)
  security_rule {
    name                       = "SSH"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow HTTP traffic
  security_rule {
    name                       = "HTTP"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow HTTPS traffic
  security_rule {
    name                       = "HTTPS"
    priority                   = 1004
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow NodePort range
  security_rule {
    name                       = "NodePort"
    priority                   = 1005
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "30000-32767"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Associate NSG with AKS subnet
resource "azurerm_subnet_network_security_group_association" "aks" {
  subnet_id                 = azurerm_subnet.aks_subnet.id
  network_security_group_id = azurerm_network_security_group.aks_nsg.id
}

# Log Analytics Workspace for AKS monitoring
resource "azurerm_log_analytics_workspace" "aks" {
  count               = var.enable_diagnostic_settings ? 1 : 0
  name                = "${local.aks_name}-logs"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.common_tags
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                = local.aks_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = local.aks_name
  kubernetes_version  = var.kubernetes_version
  tags                = local.common_tags

  # Network Profile
  network_profile {
    network_plugin     = "azure"
    network_policy     = "azure"
    service_cidr       = "10.0.0.0/16"
    dns_service_ip     = "10.0.0.10"
    outbound_type      = "loadBalancer"
  }

  # Default Node Pool
  default_node_pool {
    name                = "systempool"
    vm_size             = local.aks_vm_size
    os_disk_size_gb     = 128
    node_count          = local.aks_node_count
    enable_auto_scaling = true
    min_count           = 1
    max_count           = 3
    vnet_subnet_id      = azurerm_subnet.aks_subnet.id
    type                = "VirtualMachineScaleSets"
    max_pods            = 110
  }

  # Identity
  identity {
    type = "SystemAssigned"
  }

  # OMS Agent (Azure Monitor) - Only enable if diagnostic settings are enabled
  dynamic "oms_agent" {
    for_each = var.enable_diagnostic_settings ? [1] : []
    content {
      log_analytics_workspace_id = azurerm_log_analytics_workspace.aks[0].id
    }
  }

  # RBAC
  local_account_disabled = false

  # Support Plan
  support_plan = "KubernetesOfficial"

  # Auto Scaling
  auto_scaler_profile {
    scale_down_delay_after_add = "15m"
    scale_down_unneeded        = "15m"
  }

  # Maintenance Window
  maintenance_window {
    allowed {
      day   = "Sunday"
      hours = [0, 1, 2, 3, 4, 5, 6]
    }
  }
}

# User Node Pool for applications
resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "userpool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = local.aks_vm_size
  os_disk_size_gb       = 128
  node_count            = local.aks_user_node_count
  enable_auto_scaling   = true
  min_count             = 1
  max_count             = 5
  vnet_subnet_id        = azurerm_subnet.aks_subnet.id
  max_pods              = 110
  node_labels = {
    "node-type" = "user"
    "environment" = var.environment
  }
  node_taints = [
    "node-type=user:NoSchedule"
  ]
  tags = local.common_tags
}

# Container Registry for storing application images
resource "azurerm_container_registry" "main" {
  count               = var.enable_container_registry ? 1 : 0
  name                = "${replace(local.aks_name, "-", "")}acr"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = true
  tags                = local.common_tags
}

# AKS Pull Secret for Container Registry
resource "azurerm_kubernetes_cluster_node_pool" "user_with_acr" {
  count                 = var.enable_container_registry ? 1 : 0
  name                  = "userpool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = local.aks_vm_size
  os_disk_size_gb       = 128
  node_count            = local.aks_user_node_count
  enable_auto_scaling   = true
  min_count             = 1
  max_count             = 5
  vnet_subnet_id        = azurerm_subnet.aks_subnet.id
  max_pods              = 110
  node_labels = {
    "node-type" = "user"
    "environment" = var.environment
  }
  node_taints = [
    "node-type=user:NoSchedule"
  ]
  tags = local.common_tags

  depends_on = [azurerm_container_registry.main]
}

# Assign AKS cluster to pull from ACR
resource "azurerm_role_assignment" "aks_acr" {
  count                = var.enable_container_registry ? 1 : 0
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  role_definition_name = "AcrPull"
  scope                = azurerm_container_registry.main[0].id
}
