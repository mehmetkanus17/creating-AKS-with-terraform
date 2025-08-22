locals {
  # specify the cluster name.
  cluster_name      = "aks1"
  location          = "eastus" 
  disk_size         = "32" # If the cluster name is "stage", make it 8.
}
