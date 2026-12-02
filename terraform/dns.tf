
# ==========================================
# VILLESTAR - AZURE PRIVATE DNS
# ==========================================

# Create private DNS zone
resource "azurerm_private_dns_zone" "villestar" {
  name                = "villestar.internal"
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Link private DNS zone to Villestar VNet
resource "azurerm_private_dns_zone_virtual_network_link" "villestar" {
  name                  = "vnet-link-villestar"
  resource_group_name   = azurerm_resource_group.villestar.name
  private_dns_zone_name = azurerm_private_dns_zone.villestar.name
  virtual_network_id    = azurerm_virtual_network.villestar.id
  registration_enabled = false
}
