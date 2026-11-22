terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.123.1"
    }
  }
}

resource "proxmox_virtual_environment_vm" "ubuntu_vm" {
  name        = format("tf-ubuntu-%02d", count.index + 1)
  description = "Managed by Terraform"
  tags        = ["terraform", "ubuntu"]

  node_name = "pve"
  vm_id     = 102 + count.index

  count = var.VMs

  agent {
    # read 'Qemu guest agent' section, change to true only when ready
    enabled = false
  }
  # if agent is not enabled, the VM may not be able to shutdown properly, and may need to be forced off
  stop_on_destroy = true

  cpu {
    cores = 2
    type  = "x86-64-v2-AES" # recommended for modern CPUs
  }

  memory {
    dedicated = 4096
    floating  = 4096 # set equal to dedicated to enable ballooning
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = "20G"
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    # uncomment and specify the datastore for cloud-init disk if default `local-lvm` is not available
    # datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "${cidrhost("192.168.101.0/24", count.index + 90)}/24"
        gateway = "192.168.101.1"
      }
    }

    user_account {
      keys     = [trimspace(file(pathexpand("~/.ssh/homelab_vm.pub")))]
      username = "keisuke"
    }
  }

  clone {
    vm_id = 9000
  }

  serial_device {}

}
