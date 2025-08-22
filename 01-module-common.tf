locals {
  subnet_common     = "common"
  nodepool_common   = "common"
  node_size_common  = "Standard_E8as_v4"

}

module "common" {
  source = "./01-common-client/common"

  resource_group_name     = "rg-${local.cluster_name}-${terraform.workspace}"
  cluster_name            = "${local.cluster_name}-${terraform.workspace}"
  resource_group_location = local.location
  vnet_name               = "${local.cluster_name}-vnet"
  subnet                  = "${local.subnet_common}-subnet"
  public_ip               = local.nodepool_common
  nat_gateway             = "${local.nodepool_common}-ngw"
  nodepool                = local.nodepool_common
  node_size               = local.node_size_common
  min_count               = 2
  max_count               = 5
  max_pods                = 110
  disk_size               = local.disk_size
  storage_account         = "hedgus${local.cluster_name}${terraform.workspace}"
  nginx_ip                = "${local.cluster_name}${terraform.workspace}-nginxip"
  proxy_ip                = "${local.nodepool_common}-proxyip"
}