resource "null_resource" "block_storage" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/block-storage/"
  }

  depends_on = [
    azurerm_managed_disk.pv-clickhouse,
    azurerm_managed_disk.pv-mongodb,
    azurerm_managed_disk.pv-redis-master,
    azurerm_managed_disk.pv-redis-replica,
    azurerm_managed_disk.pv-redis-master-ratelimit,
    azurerm_managed_disk.pv-redis-replica-ratelimit
  ]
}

resource "null_resource" "data_volume" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/data-volume/"
  }

  depends_on = [
    azurerm_kubernetes_cluster.aks1
   ]
}

resource "null_resource" "cp_data" {
  provisioner "local-exec" {
    command      = "kubectl cp ./manifest_files/data/ transient-pod:/"
  }

  depends_on = [
    helm_release.cert_manager,
    helm_release.ingress-nginx,
    helm_release.kube-prometheus-stack,
    helm_release.clickhouse,
    helm_release.mongodb,
    helm_release.redpanda,
    helm_release.redis,
    helm_release.redis-ratelimit
   ]
}

resource "null_resource" "cluster_issuer" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/docs/infra/cert-cluster-issuer.yaml"
  }

  depends_on = [
    helm_release.cert_manager
   ]
}

resource "null_resource" "deploy_manager" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/manager"
  }

  depends_on = [
    null_resource.cp_data
   ]
}

# assign proxy-ip to new proxy app
data "azurerm_public_ip" "proxy_ip" {
  name                = azurerm_public_ip.proxy.name
  resource_group_name = data.azurerm_resource_group.mc_rg.name
}

output "proxy_ip_address" {
  value = data.azurerm_public_ip.proxy_ip.ip_address

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}

locals {
  proxy_ip = data.azurerm_public_ip.proxy_ip.ip_address
}

# locals {
#   mc_resource_group = "MC_${var.resource_group_name}_${var.cluster_name}_${var.resource_group_location}"
# }

resource "null_resource" "update_proxy_load_balancer_ip" {
  provisioner "local-exec" {
    command = <<-EOT
      proxy_ip=$(az network public-ip list -g "MC_${var.resource_group_name}_${var.cluster_name}_${var.resource_group_location}" --query "[?name=='${var.proxy_ip}'].ipAddress" -o tsv)
      sed -i 's|service.beta.kubernetes.io/azure-load-balancer-ipv4: ".*"|service.beta.kubernetes.io/azure-load-balancer-ipv4: "'$${proxy_ip}'"|' ./manifest_files/${var.cluster_name}/proxy/proxy.yaml
    EOT
  }

  depends_on = [
    null_resource.cp_data
  ]
}

resource "null_resource" "deploy_proxy" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/proxy"
  }

  depends_on = [
    null_resource.cp_data
   ]
}

resource "null_resource" "deploy_app" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/app"
  }

  depends_on = [
    null_resource.cp_data
   ]
}