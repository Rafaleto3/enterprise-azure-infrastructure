mock_provider "azurerm" {}

variables {
  subscription_id  = "00000000-0000-0000-0000-000000000010"
  tenant_id        = "00000000-0000-0000-0000-000000000011"
  suffix           = "mock123"
  confirm_lab_only = true

  ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDueAw1QRGtO+sYDw9CnPb6Bx3y7pxZfVfS1RwoMcTZE37+BDgU/oCSNRGYR+PvdIv5PUm4r9gvnlv8u7iv9b+th+hNREAPqH/82r1nS5A19dy30AGaxFE0wp2cl90ulyU47KWR4JYq0a5WFCuUnw+IIiFUZoNeH/akc6uNdZ7MY8jEgG342Zj0pzrN2Sh8IWrNXyH9LP2elS/xwWdAfVnNkwUF5FfC0FrFnAKLMabD97WxlMGQLW/wbPI3MNNUk8PbbYFXEI8P2iESo0+9MIU/ScTVEpOhIagLRaoaauJay8WsxmTvRJ/F4sWMtdtxM3g7kWPO7Fop8y8QaH6TpHdv"
}
run "secure_defaults" {
  command = plan
  assert {
    condition     = length(azurerm_public_ip.egress) == 0 && !azurerm_subnet.compute.default_outbound_access_enabled
    error_message = "Default deployment must not expose a public IP or implicit outbound connectivity."
  }
  assert {
    condition     = one(azurerm_network_security_group.compute.security_rule).access == "Deny"
    error_message = "Compute NSG must deny unsolicited inbound."
  }
  assert {
    condition     = azurerm_linux_virtual_machine.lab.disable_password_authentication && !azurerm_storage_account.lab.shared_access_key_enabled
    error_message = "VM passwords and storage shared keys must be disabled."
  }
  assert {
    condition     = !azurerm_storage_account.lab.public_network_access_enabled && !azurerm_key_vault.lab.public_network_access_enabled && length(azurerm_private_endpoint.service) == 2
    error_message = "Vault and blob storage must use private access."
  }
}
