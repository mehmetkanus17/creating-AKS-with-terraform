# deploy aks1-prod chart
resource "helm_release" "aks1_prod_chart" {
  name       = "aks1-prod"
  chart      = "./aks1-prod-kubernetes-chart"
  namespace = "default"

  set {
    name  = "grafana.adminPassword"
    value = "xxxxxxxxxxxxxxxxxxxxxxxx"
  }

}