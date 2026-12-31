resource "proxmox_virtual_environment_vm" "k3s_test" {
  name      = "k3s-test"
  node_name = "pve"
  vm_id     = 9100

  clone {
    vm_id = 9000
    full  = false
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  agent {
    enabled = true
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "192.168.56.30/24"
        gateway = "192.168.56.10"
      }
    }

    dns {
      servers = ["1.1.1.1"]
    }

    user_account {
      username = "ubuntu"
      keys     = [trimspace(file(pathexpand("~/.ssh/packer_ed25519.pub")))]
    }
  }
}
