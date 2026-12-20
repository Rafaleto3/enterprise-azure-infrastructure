output "resource_group" {
  value = azurerm_resource_group.lab.name
}
output "vm_name" {
  value = azurerm_linux_virtual_machine.lab.name
}
output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}
output "storage_account" {
  value = azurerm_storage_account.lab.name
}
output "vault_name" {
  value = azurerm_key_vault.lab.name
}
output "workspace_id" {
  value = azurerm_log_analytics_workspace.lab.workspace_id
}
