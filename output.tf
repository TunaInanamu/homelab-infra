output "vm_ips" {
  value = {
    for vm in proxmox_virtual_environment_vm.ubuntu_vm :
    vm.name => split("/", vm.initialization[0].ip_config[0].ipv4[0].address)[0]
  }
}