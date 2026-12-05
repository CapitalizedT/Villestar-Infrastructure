# ==========================================
# VILLESTAR - NETWORK SECURITY GROUPS
# ==========================================

# Web Tier NSG
resource "azurerm_network_security_group" "web" {
  name                = "nsg-villestar-web"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Application Tier NSG
resource "azurerm_network_security_group" "application" {
  name                = "nsg-villestar-app"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Database Tier NSG
resource "azurerm_network_security_group" "database" {
  name                = "nsg-villestar-db"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Management Tier NSG
resource "azurerm_network_security_group" "management" {
  name                = "nsg-villestar-mgmt"
  location            = azurerm_resource_group.villestar.location
  resource_group_name = azurerm_resource_group.villestar.name

  tags = {
    Project     = "villestar"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# ==========================================
# VILLESTAR - NETWORK SECURITY RULES
# ==========================================

# Allow HTTP traffic to the Web Tier
resource "azurerm_network_security_rule" "web_allow_http" {
  name                       = "Allow-HTTP"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "80"
  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.web.name
}

# Allow HTTPS traffic to the Web Tier
resource "azurerm_network_security_rule" "web_allow_https" {
  name                       = "Allow-HTTPS"
  priority                   = 110
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "443"
  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.web.name
}


# ==========================================
# VILLESTAR - NSG SUBNET ASSOCIATIONS
# ==========================================

# Associate Web NSG
resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.web.id
}

# Associate Application NSG
resource "azurerm_subnet_network_security_group_association" "application" {
  subnet_id                 = azurerm_subnet.application.id
  network_security_group_id = azurerm_network_security_group.application.id
}

# Associate Database NSG
resource "azurerm_subnet_network_security_group_association" "database" {
  subnet_id                 = azurerm_subnet.database.id
  network_security_group_id = azurerm_network_security_group.database.id
}

# Associate Management NSG
resource "azurerm_subnet_network_security_group_association" "management" {
  subnet_id                 = azurerm_subnet.management.id
  network_security_group_id = azurerm_network_security_group.management.id
}


# ==========================================
# WEB TO APPLICATION TRAFFIC
# ==========================================

resource "azurerm_network_security_rule" "app_allow_web" {
  name                       = "Allow-Web-Tier"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "8080"
  source_address_prefix      = "10.10.1.0/24"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.application.name
}

# ==========================================
# APPLICATION TO DATABASE TRAFFIC
# ==========================================

resource "azurerm_network_security_rule" "db_allow_application" {
  name                       = "Allow-Application-Tier"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "1433"
  source_address_prefix      = "10.10.2.0/24"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.database.name
}

# ==========================================
# BLOCK UNAUTHORIZED DATABASE ACCESS
# ==========================================

resource "azurerm_network_security_rule" "db_deny_other_vnet" {
  name                       = "Deny-Other-VNet-Traffic"
  priority                   = 200
  direction                  = "Inbound"
  access                     = "Deny"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "VirtualNetwork"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.database.name
}


# ==========================================
# BLOCK UNAUTHORIZED INTERNAL ACCESS TO APP
# ==========================================

resource "azurerm_network_security_rule" "app_deny_other_vnet" {
  name                       = "Deny-Other-VNet-Traffic"
  priority                   = 200
  direction                  = "Inbound"
  access                     = "Deny"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "VirtualNetwork"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.application.name
}

# ==========================================
# BLOCK UNAUTHORIZED INTERNAL ACCESS TO WEB
# ==========================================

resource "azurerm_network_security_rule" "web_deny_other_vnet" {
  name                       = "Deny-Other-VNet-Traffic"
  priority                   = 200
  direction                  = "Inbound"
  access                     = "Deny"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "VirtualNetwork"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.web.name
}


# ==========================================
# VILLESTAR - CONTROLLED MANAGEMENT ACCESS
# ==========================================

# Management access to Web Tier
resource "azurerm_network_security_rule" "web_allow_management" {
  name                       = "Allow-Management-Access"
  priority                   = 120
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_ranges    = ["22", "3389"]
  source_address_prefix      = "10.10.4.0/24"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.web.name
}

# Management access to Application Tier
resource "azurerm_network_security_rule" "app_allow_management" {
  name                       = "Allow-Management-Access"
  priority                   = 120
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_ranges    = ["22", "3389"]
  source_address_prefix      = "10.10.4.0/24"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.application.name
}

# Management access to Database Tier
resource "azurerm_network_security_rule" "db_allow_management" {
  name                       = "Allow-Management-Access"
  priority                   = 120
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_ranges    = ["22", "3389"]
  source_address_prefix      = "10.10.4.0/24"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.database.name
}

# ==========================================
# MANAGEMENT TIER SECURITY
# ==========================================

resource "azurerm_network_security_rule" "mgmt_deny_other_vnet" {
  name                       = "Deny-Other-VNet-Traffic"
  priority                   = 200
  direction                  = "Inbound"
  access                     = "Deny"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "VirtualNetwork"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.villestar.name
  network_security_group_name = azurerm_network_security_group.management.name
}