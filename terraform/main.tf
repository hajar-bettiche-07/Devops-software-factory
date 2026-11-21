terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.98"
    }
  }
}

provider "proxmox" {
  endpoint = var.proxmox_endpoint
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

variable "proxmox_endpoint" {
  description = "Adresse de l'API Proxmox"
  type        = string
}
