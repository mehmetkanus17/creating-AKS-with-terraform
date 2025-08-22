# Azure Key Vault
data "azurerm_key_vault" "aks1" {
  name                = "xxxxxxxx-staging"
  resource_group_name = "rg-xxxxxxxx-staging"
}

# Secret in azure key vault
data "azurerm_key_vault_secret" "aks1" {
  name         = "XXXXXXX-TOKEN"
  key_vault_id = data.azurerm_key_vault.aks1.id
}

# create secret ghcr
resource "null_resource" "create_docker_registry_secret" {
  provisioner "local-exec" {
    command = "kubectl create secret docker-registry ghcr --docker-server=https://ghcr.io --docker-username=xxxxxxxxglobal --docker-password=${data.azurerm_key_vault_secret.aks1.value} --docker-email=info@xxxxxxxx.com"

    environment = {
      HEDGUS-TOKEN = data.azurerm_key_vault_secret.aks1.value
    }
  }

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}
