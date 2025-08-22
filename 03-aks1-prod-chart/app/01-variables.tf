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

variable "cluster_name" {
  type        = string
  description = "The name of the Kubernetes cluster"
}