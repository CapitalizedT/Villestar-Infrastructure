
# ==========================================
# VILLESTAR - AZURE NETWORK INFRASTRUCTURE
# ==========================================

# Main Azure Virtual Network
resource "azurerm_virtual_network" "villestar" {
  name                = "vnet-villestar-prod"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name
  address_space       = ["10.10.0.0/16"]

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Web Subnet
resource "azurerm_subnet" "web" {
  name                 = "snet-web"
  resource_group_name  = azurerm_resource_group.villestar.name
  virtual_network_name = azurerm_virtual_network.villestar.name
  address_prefixes     = ["10.10.1.0/24"]
}

# Application Subnet
resource "azurerm_subnet" "application" {
  name                 = "snet-application"
  resource_group_name  = azurerm_resource_group.villestar.name
  virtual_network_name = azurerm_virtual_network.villestar.name
  address_prefixes     = ["10.10.2.0/24"]
}

# Database Subnet
resource "azurerm_subnet" "database" {
  name                 = "snet-database"
  resource_group_name  = azurerm_resource_group.villestar.name
  virtual_network_name = azurerm_virtual_network.villestar.name
  address_prefixes     = ["10.10.3.0/24"]
}

# Management Subnet
resource "azurerm_subnet" "management" {
  name                 = "snet-management"
  resource_group_name  = azurerm_resource_group.villestar.name
  virtual_network_name = azurerm_virtual_network.villestar.name
  address_prefixes     = ["10.10.4.0/24"]
}
