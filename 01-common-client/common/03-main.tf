# resource_group
resource "azurerm_resource_group" "aks1" {
  name     = var.resource_group_name
  location = var.resource_group_location
}

# virtual_network
resource "azurerm_virtual_network" "common" {
  name                = var.vnet_name
  location            = var.resource_group_location
  resource_group_name = azurerm_resource_group.aks1.name
  address_space       = ["10.240.0.0/16"]

  depends_on = [
    azurerm_resource_group.aks1
  ]
}

# subnet
resource "azurerm_subnet" "common" {
  name                 = var.subnet
  resource_group_name  = azurerm_resource_group.aks1.name
  virtual_network_name = azurerm_virtual_network.common.name
  address_prefixes     = ["10.240.0.0/22"]

  depends_on = [
    azurerm_virtual_network.common
  ]
}

# public_ip
resource "azurerm_public_ip" "common" {
  name                = "${var.public_ip}out"
  resource_group_name = azurerm_resource_group.aks1.name
  location            = var.resource_group_location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  zones               = ["1", "2", "3"]

  depends_on = [
    azurerm_subnet.common
  ]
}

# nginx public ip
resource "azurerm_public_ip" "nginx" {
  name                = var.nginx_ip
  resource_group_name = data.azurerm_resource_group.mc_rg.name
  location            = var.resource_group_location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  zones               = ["1", "2", "3"]

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# proxy public ip
resource "azurerm_public_ip" "proxy" {
  name                = var.proxy_ip
  resource_group_name = data.azurerm_resource_group.mc_rg.name
  location            = var.resource_group_location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  zones               = ["1", "2", "3"]

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# nat_gateway
resource "azurerm_nat_gateway" "common" {
  name                = var.nat_gateway
  location            = var.resource_group_location
  resource_group_name = azurerm_resource_group.aks1.name
  sku_name            = "Standard"

  depends_on = [
    azurerm_public_ip.common
  ]
}

# nat_gateway_public_ip_association
resource "azurerm_nat_gateway_public_ip_association" "common" {
  nat_gateway_id       = azurerm_nat_gateway.common.id
  public_ip_address_id = azurerm_public_ip.common.id

  depends_on = [
    azurerm_nat_gateway.common
  ]
}

# subnet_nat_gateway_association
resource "azurerm_subnet_nat_gateway_association" "common" {
  subnet_id      = azurerm_subnet.common.id
  nat_gateway_id = azurerm_nat_gateway.common.id

  depends_on = [
    azurerm_nat_gateway.common,
  ]
}

# Azure AKS latest Version
data "azurerm_kubernetes_service_versions" "current" {
  location        = var.resource_group_location
  include_preview = false
}

# Azure AKS
resource "azurerm_kubernetes_cluster" "aks1" {
  name                              = var.cluster_name
  location                          = var.resource_group_location
  resource_group_name               = azurerm_resource_group.aks1.name
  dns_prefix                        = "k8s"
  role_based_access_control_enabled = true
  sku_tier                          = "Standard"
  kubernetes_version                = data.azurerm_kubernetes_service_versions.current.latest_version

  default_node_pool {
    name = var.nodepool
    vm_size             = var.node_size
    enable_auto_scaling = true
    min_count           = var.min_count
    max_count           = var.max_count
    max_pods            = var.max_pods
    vnet_subnet_id      = azurerm_subnet.common.id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "standard"
  }

  # azure_active_directory_role_based_access_control {
  #   azure_rbac_enabled = true
  # }

  provisioner "local-exec" {
    command = "az account set --subscription ddf05ef9-0b0a-4ae8-913a-5b11691ed694"
  }

  provisioner "local-exec" {
    command = "az aks get-credentials --resource-group ${var.resource_group_name} --name ${var.cluster_name} --overwrite-existing"
  }

  depends_on = [
    azurerm_subnet_nat_gateway_association.common,
    azurerm_nat_gateway_public_ip_association.common
  ]
}

# storage_account
# resource "azurerm_storage_account" "storage_account" {
#   name                     = var.storage_account
#   resource_group_name      = azurerm_resource_group.aks1.name
#   location                 = var.resource_group_location
#   account_tier             = "Standard"
#   account_replication_type = "GRS"

#   depends_on = [
#     azurerm_resource_group.aks1
#   ]
# }



