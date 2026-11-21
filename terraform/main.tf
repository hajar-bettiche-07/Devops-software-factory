terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.98"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://172.22.224.1:8006/"
  api_token = var.proxmox_api_token
  insecure  = true
}

variable "proxmox_api_token" {
  description = "Token API Proxmox"
  type        = string
  sensitive   = true
}

data "proxmox_virtual_environment_nodes" "available" {}

output "proxmox_nodes" {
  description = "Liste des noeuds Proxmox disponibles"
  value       = data.proxmox_virtual_environment_nodes.available
}
