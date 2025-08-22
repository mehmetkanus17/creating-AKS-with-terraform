# cert-manager
resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  namespace  = "cert-manager"
  # create_namespace = true

  set {
    name  = "installCRDs"
    value = "true"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# ingress-nginx and associate prod-ngnxip
data "azurerm_public_ip" "nginx_ip" {
  name                = azurerm_public_ip.nginx.name
  resource_group_name = data.azurerm_resource_group.mc_rg.name
}

output "public_ip_address" {
  value = data.azurerm_public_ip.nginx_ip.ip_address

  depends_on = [
    azurerm_kubernetes_cluster.aks1
  ]
}


locals {
  nginx_ip = data.azurerm_public_ip.nginx_ip.ip_address
}

resource "helm_release" "ingress-nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace = "nginx"
  # create_namespace = true
  
  set {
    name  = "controller.service.externalTrafficPolicy"
    value = "Local"
  }

  set {
    name  = "controller.allowSnippetAnnotations"
    value = "true"
  }

  set {
    name  = "controller.service.loadBalancerIP"
    value = local.nginx_ip
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# kube-prometheus-stack
resource "helm_release" "kube-prometheus-stack" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace = "monitoring"
  # create_namespace = true
  
  set {
    name  = "grafana.adminPassword"
    value = "asHedgus_grafana_123*-"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# clickhouse
resource "helm_release" "clickhouse" {
  name       = "clickhouse"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "clickhouse"
  namespace = "clickhouse"
  # create_namespace = true
  
  set {
    name  = "auth.username"
    value = "xxxxxxxx"
  }

  set {
    name  = "auth.password"
    value = "asHedgus_clickhouse_123*-"
  }

  set {
    name  = "shards"
    value = "1"
  }

  set {
    name  = "replicaCount"
    value = "1"
  }

  set {
    name  = "persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "zookeeper.enabled"
    value = "false"
  }

  set {
    name  = "persistence.storageClass"
    value = "managed-premium"
  }


  set {
    name  = "persistence.existingClaim"
    value = "pvc-clickhouse"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# mongodb
resource "helm_release" "mongodb" {
  name       = "mongodb"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "mongodb"
  namespace = "mongodb"
  # create_namespace = true
  
  set {
    name  = "auth.rootUser"
    value = "xxxxxxxx"
  }

  set {
    name  = "auth.rootPassword"
    value = "asHedgus_mongodb_123*-"
  }

  set {
    name  = "replicaCount"
    value = "1"
  }

  set {
    name  = "persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "persistence.storageClass"
    value = "managed-premium"
  }

  set {
    name  = "persistence.existingClaim"
    value = "pvc-mongodb"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# redpanda
resource "helm_release" "redpanda" {
  name       = "redpanda"
  repository = "https://charts.redpanda.com/"
  chart      = "redpanda"
  namespace = "kafka"
  # create_namespace = true
  
  set {
    name  = "tls.enabled"
    value = "false"
  }

  set {
    name  = "config.cluster.auto_create_topics_enabled"
    value = "true"
  }

  set {
    name  = "statefulset.replicas"
    value = 1
  }

  set {
    name  = "storage.persistentVolume.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "storage.persistentVolume.storageClass"
    value = "managed-premium"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# redis
resource "helm_release" "redis" {
  name       = "redis"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "redis"
  namespace = "redis"
  # create_namespace = true
  
  set {
    name  = "auth.password"
    value = "asHedgus_redis_123*-"
  }

  set {
    name  = "master.count"
    value = "1"
  }

  set {
    name  = "master.persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "master.persistence.storageClass"
    value = "managed-premium"
  }

  set {
    name  = "master.persistence.existingClaim"
    value = "pvc-redis-master"
  }

  set {
    name  = "replica.replicaCount"
    value = "1"
  }

  set {
    name  = "replica.persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "replica.persistence.storageClass"
    value = "managed-premium"
  }

  set {
    name  = "replica.persistence.existingClaim"
    value = "pvc-redis-replica"
  }

  depends_on = [
    null_resource.block_storage
   ]
}

# redis-ratelimit
resource "helm_release" "redis-ratelimit" {
  name       = "redis-ratelimit"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "redis"
  namespace = "redis-ratelimit"
  # create_namespace = true
  
  set {
    name  = "auth.password"
    value = "asHedgus_redis_123*-"
  }

  set {
    name  = "master.count"
    value = "1"
  }

  set {
    name  = "master.persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "master.persistence.storageClass"
    value = "managed-premium"
  }

  set {
    name  = "master.persistence.existingClaim"
    value = "pvc-redis-master-ratelimit"
  }

  set {
    name  = "replica.replicaCount"
    value = "1"
  }

  set {
    name  = "replica.persistence.size"
    value = "${var.disk_size}Gi"
  }

  set {
    name  = "replica.persistence.storageClass"
    value = "managed-premium"
  }

  set {
    name  = "replica.persistence.existingClaim"
    value = "pvc-redis-replica-ratelimit"
  }

  depends_on = [
    null_resource.block_storage
   ]
}