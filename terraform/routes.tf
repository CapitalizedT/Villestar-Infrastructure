
# ==========================================
# VILLESTAR - AZURE ROUTE TABLES
# ==========================================

# Web Tier Route Table
resource "azurerm_route_table" "web" {
  name                = "rt-villestar-web"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Application Tier Route Table
resource "azurerm_route_table" "application" {
  name                = "rt-villestar-app"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Database Tier Route Table
resource "azurerm_route_table" "database" {
  name                = "rt-villestar-db"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Associate web subnet with web route table
resource "azurerm_subnet_route_table_association" "web" {
  subnet_id      = azurerm_subnet.web.id
  route_table_id = azurerm_route_table.web.id
}

# Associate application subnet with application route table
resource "azurerm_subnet_route_table_association" "application" {
  subnet_id      = azurerm_subnet.application.id
  route_table_id = azurerm_route_table.application.id
}

# Associate database subnet with database route table
resource "azurerm_subnet_route_table_association" "database" {
  subnet_id      = azurerm_subnet.database.id
  route_table_id = azurerm_route_table.database.id
}