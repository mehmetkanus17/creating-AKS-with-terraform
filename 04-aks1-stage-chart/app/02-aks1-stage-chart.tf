# deploy aks1-stage chart
resource "helm_release" "aks1_stage_chart" {
  name       = "aks1-stage"
  chart      = "./aks1-stage-kubernetes-chart"
  namespace = "default"

  set {
    name  = "grafana.adminPassword"
    value = "xxxxxxxxxxxxxxxxxxxxxxxx"
  }

}