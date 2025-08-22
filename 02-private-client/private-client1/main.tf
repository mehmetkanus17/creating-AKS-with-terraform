data "azurerm_resource_group" "aks1" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "common" {
  name                = var.vnet_name
  resource_group_name = var.resource_group_name
}

data "azurerm_kubernetes_cluster" "aks1" {
  name                = var.cluster_name
  resource_group_name = data.azurerm_resource_group.aks1.name
}

resource "azurerm_subnet" "client1" {
  name                 = var.subnet
  resource_group_name  = data.azurerm_resource_group.aks1.name
  virtual_network_name = data.azurerm_virtual_network.common.name
  address_prefixes     = ["10.240.4.0/22"]
}

resource "azurerm_public_ip" "client1" {
  name                = "${var.public_ip}out"
  resource_group_name = data.azurerm_resource_group.aks1.name
  location            = var.resource_group_location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  zones               = ["1", "2", "3"]

  depends_on = [
    azurerm_subnet.client1
  ]
}

resource "azurerm_nat_gateway" "client1" {
  name                = var.nat_gateway
  location            = var.resource_group_location
  resource_group_name = data.azurerm_resource_group.aks1.name
  sku_name            = "Standard"

  depends_on = [
    azurerm_public_ip.client1
  ]
}

resource "azurerm_nat_gateway_public_ip_association" "client1" {
  nat_gateway_id       = azurerm_nat_gateway.client1.id
  public_ip_address_id = azurerm_public_ip.client1.id

  depends_on = [
    azurerm_nat_gateway.client1
  ]
}

resource "azurerm_subnet_nat_gateway_association" "client1" {
  subnet_id      = azurerm_subnet.client1.id
  nat_gateway_id = azurerm_nat_gateway.client1.id

  depends_on = [
    azurerm_nat_gateway.client1
  ]
}

resource "azurerm_kubernetes_cluster_node_pool" "client1" {
  name                  = var.nodepool
  kubernetes_cluster_id = data.azurerm_kubernetes_cluster.aks1.id
  vm_size               = var.node_size
  min_count             = var.min_count
  max_count             = var.max_count
  enable_auto_scaling   = true
  max_pods              = var.max_pods
  vnet_subnet_id        = azurerm_subnet.client1.id
  node_taints           = ["node=private:NoSchedule"]
  }