# get MC Resource Group
locals {
  mc_resource_group = "MC_${var.resource_group_name}_${var.cluster_name}_${var.resource_group_location}"
}

data "azurerm_resource_group" "mc_rg" {
  name = local.mc_resource_group

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-clickhouse
resource "azurerm_managed_disk" "pv-clickhouse" {
  name                 = "pv-clickhouse"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-mongodb
resource "azurerm_managed_disk" "pv-mongodb" {
  name                 = "pv-mongodb"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-redis-master
resource "azurerm_managed_disk" "pv-redis-master" {
  name                 = "pv-redis-master"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-redis-replica
resource "azurerm_managed_disk" "pv-redis-replica" {
  name                 = "pv-redis-replica"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-redis-master-ratelimit
resource "azurerm_managed_disk" "pv-redis-master-ratelimit" {
  name                 = "pv-redis-master-ratelimit"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

# pv-redis-replica-ratelimit
resource "azurerm_managed_disk" "pv-redis-replica-ratelimit" {
  name                 = "pv-redis-replica-ratelimit"
  location             = var.resource_group_location
  resource_group_name  = data.azurerm_resource_group.mc_rg.name
  storage_account_type = "Premium_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.disk_size

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}