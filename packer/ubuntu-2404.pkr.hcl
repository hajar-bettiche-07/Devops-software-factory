packer {
  required_plugins {
    proxmox = {
      version = "= 1.2.4"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

variable "proxmox_url" {
  type    = string
  default = "https://192.168.56.10:8006/api2/json"
}

variable "proxmox_username" {
  type    = string
  default = "terraform@pve!tf"
}

variable "proxmox_token" {
  type      = string
  sensitive = true
}

variable "proxmox_node" {
  type    = string
  default = "pve"
}

source "proxmox-iso" "ubuntu" {
  proxmox_url              = var.proxmox_url
  username                 = var.proxmox_username
  token                    = var.proxmox_token
  insecure_skip_tls_verify = true

  node          = var.proxmox_node
  vm_id         = 9000
  vm_name       = "ubuntu-2404-template"
  template_name = "ubuntu-2404-template"

  cores     = 2
  memory    = 2048
  os        = "l26"
  boot_wait = "10s"
  boot      = "order=scsi0;ide2"

  boot_command = [
    "e<wait>",
    "<down><down><down><end>",
    "<left><left><left>",
    "autoinstall ds=nocloud ",
    "<f10>"
  ]

  boot_iso {
    iso_file = "local:iso/ubuntu-24.04.3-live-server-amd64.iso"
    unmount  = true
  }
  additional_iso_files {
    iso_file = "local:iso/ubuntu-autoinstall-v2.iso"
    unmount  = true
  }
  disks {
    disk_size    = "20G"
    storage_pool = "local-lvm"
    type         = "scsi"
  }

  network_adapters {
    model  = "virtio"
    bridge = "vmbr0"
  }

  cloud_init              = true
  cloud_init_storage_pool = "local-lvm"
  qemu_agent              = true
  ssh_username            = "ubuntu"
  ssh_private_key_file    = pathexpand("~/.ssh/packer_ed25519")
  ssh_timeout             = "30m"
}

build {
  sources = ["source.proxmox-iso.ubuntu"]
}
