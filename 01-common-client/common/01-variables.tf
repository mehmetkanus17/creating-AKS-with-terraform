variable "resource_group_name" {
  type        = string
  description = "The name of the resource group"
}

variable "resource_group_location" {
  type        = string
  description = "Location of the resource group."
}

variable "vnet_name" {
  type        = string
  description = "The name of the virtual network"
}

variable "subnet" {
  type        = string
  description = "The name of the subnet"
}

variable "public_ip" {
  type        = string
  description = "The name of the public IP"
}

variable "nat_gateway" {
  type        = string
  description = "The name of the NAT gateway"
}

variable "cluster_name" {
  type        = string
  description = "The name of the Kubernetes cluster"
}

variable "nodepool" {
  type        = string
  description = "The name of the node pool"
}

variable "node_size" {
  type        = string
  description = "The size of the node VMs"
}

variable "min_count" {
  type        = number
  description = "Minimum number of nodes in the node pool"
}

variable "max_count" {
  type        = number
  description = "Maximum number of nodes in the node pool"
}

variable "max_pods" {
  type        = number
  description = "Maximum number of pods per node"
}

variable "disk_size" {
  type        = string
  description = "disk_size_gb"
}

variable "storage_account" {
  type        = string
  description = "storage_account"
}

variable "nginx_ip" {
  type        = string
  description = "nginx_ip"
}

variable "proxy_ip" {
  type        = string
  description = "proxy_ip"
}