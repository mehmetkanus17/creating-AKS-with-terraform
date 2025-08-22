module "deploy_aks1_stage" {
  source = "./04-aks1-stage-chart/app"

  resource_group_name     = "rg-${local.cluster_name}-${terraform.workspace}"
  cluster_name            = "${local.cluster_name}-${terraform.workspace}"
  resource_group_location = local.location
  vnet_name               = "${local.cluster_name}-vnet"
  subnet                  = "${local.subnet_common}-subnet"
}