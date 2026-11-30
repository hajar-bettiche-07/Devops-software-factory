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

# Jamais dans Git : fourni par la variable d'environnement PKR_VAR_proxmox_token
variable "proxmox_token" {
  type      = string
  sensitive = true
}

variable "proxmox_node" {
  type    = string
  default = "pve"
}

# 9001 par defaut : ne touche pas au template 9000 qui fonctionne
variable "vm_id" {
  type    = number
  default = 9001
}

variable "template_name" {
  type    = string
  default = "ubuntu-2404-template-v2"
}

# Doit correspondre a l'IP de build dans http/user-data
variable "build_ip" {
  type    = string
  default = "192.168.56.20"
}

source "proxmox-iso" "ubuntu" {
  proxmox_url              = var.proxmox_url
  username                 = var.proxmox_username
  token                    = var.proxmox_token
  insecure_skip_tls_verify = true

  node                 = var.proxmox_node
  vm_id                = var.vm_id
  vm_name              = var.template_name
  template_name        = var.template_name
  template_description = "Ubuntu 24.04 (Packer). cloud-init actif, sudo NOPASSWD, compte ubuntu verrouille, reseau fourni par cloud-init"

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

  # Packer fabrique lui-meme l'ISO cloud-init a partir de http/ (reproductible)
  additional_iso_files {
    cd_files         = ["./http/meta-data", "./http/user-data"]
    cd_label         = "cidata"
    iso_storage_pool = "local"
    unmount          = true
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

  # Connexion SSH directe a l'IP de build (pas de detection par l'agent)
  ssh_host             = var.build_ip
  ssh_username         = "ubuntu"
  ssh_private_key_file = pathexpand("~/.ssh/packer_ed25519")
  ssh_timeout          = "30m"
}

build {
  sources = ["source.proxmox-iso.ubuntu"]

  # Preparation au clonage (corrections du 26/11 automatisees)
  provisioner "shell" {
    inline = [
      "sudo cloud-init status --wait || true",
      "sudo rm -f /etc/cloud/cloud-init.disabled",
      "sudo rm -f /etc/cloud/cloud.cfg.d/99-installer.cfg /etc/cloud/cloud.cfg.d/90-installer-network.cfg /etc/cloud/cloud.cfg.d/subiquity-disable-cloudinit-networking.cfg",
      "sudo rm -f /etc/netplan/*.yaml",
      "sudo passwd -l ubuntu",
      "sudo apt-get clean",
      "sudo cloud-init clean --logs --machine-id --seed",
      "sudo rm -f /etc/ssh/ssh_host_*",
      "sudo rm -f /var/lib/dbus/machine-id && sudo ln -s /etc/machine-id /var/lib/dbus/machine-id",
      "sudo rm -f /home/ubuntu/.ssh/authorized_keys",
      "sync"
    ]
  }
}
