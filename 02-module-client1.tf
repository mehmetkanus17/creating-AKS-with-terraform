locals {
  subnet_client1    = "client1"
  nodepool_client1  = "client1"
  node_size_client1 = "Standard_D8ds_v5"
}

module "client1" {
  source = "./02-private-client/private-client1"

  resource_group_name     = "rg-${local.cluster_name}-${terraform.workspace}"
  cluster_name            = "${local.cluster_name}-${terraform.workspace}"
  resource_group_location = local.location
  vnet_name               = "${local.cluster_name}-vnet"
  subnet                  = "${local.subnet_client1}-subnet"
  public_ip               = local.nodepool_client1
  nat_gateway             = "${local.nodepool_client1}-ngw"
  nodepool                = local.nodepool_client1
  node_size               = local.node_size_client1
  min_count               = 1
  max_count               = 2
  max_pods                = 110
  disk_size               = local.disk_size
  storage_account         = "xxxxxxxx${local.cluster_name}-${terraform.workspace}"
  proxy_ip                = "${local.nodepool_client1}-proxyip"
}

