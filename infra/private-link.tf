locals {
  private_services = var.enable_private_endpoints ? {
    blob = {
      target = azurerm_storage_account.lab.id
      zone   = "privatelink.blob.core.windows.net"
      group  = "blob"
    }
    vault = {
      target = azurerm_key_vault.lab.id
      zone   = "privatelink.vaultcore.azure.net"
      group  = "vault"
    }
  } : {}
}

resource "azurerm_private_dns_zone" "service" {
  for_each            = local.private_services
  name                = each.value.zone
  resource_group_name = azurerm_resource_group.lab.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "service" {
  for_each              = local.private_services
  name                  = "link-${each.key}"
  resource_group_name   = azurerm_resource_group.lab.name
  private_dns_zone_name = azurerm_private_dns_zone.service[each.key].name
  virtual_network_id    = azurerm_virtual_network.lab.id
  registration_enabled  = false
}

resource "azurerm_private_endpoint" "service" {
  for_each            = local.private_services
  name                = "pe-${each.key}-${var.suffix}"
  resource_group_name = azurerm_resource_group.lab.name
  location            = var.location
  subnet_id           = azurerm_subnet.endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-${each.key}"
    private_connection_resource_id = each.value.target
    subresource_names              = [each.value.group]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.service[each.key].id]
  }
}
