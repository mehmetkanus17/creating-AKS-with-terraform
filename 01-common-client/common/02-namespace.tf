resource "null_resource" "createing_namespace" {
  provisioner "local-exec" {
    command      = "kubectl apply -f ./manifest_files/${var.cluster_name}/namespace/namespace.yaml"
  }

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}