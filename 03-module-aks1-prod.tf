module "deploy_aks1_prod" {
  source = "./03-aks1-prod-chart/app"

  resource_group_name     = "rg-${local.cluster_name}-${terraform.workspace}" 
  cluster_name            = "${local.cluster_name}-${terraform.workspace}"
  resource_group_location = local.location
  vnet_name               = "${local.cluster_name}-vnet"
  subnet                  = "${local.subnet_common}-subnet"
}