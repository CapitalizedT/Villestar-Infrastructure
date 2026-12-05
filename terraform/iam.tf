
# ==========================================
# IDENTITY AND ACCESS MANAGEMENT
# ==========================================

# Retrieve existing resource group
data "azurerm_resource_group" "main" {
  name = "rg-villestar-lab"
}

# Network Administrator Security Group
resource "azuread_group" "network_admins" {
  display_name     = "SG-Villestar-Network-Admins"
  description      = "Manages Villestar network infrastructure"
  security_enabled = true
}

# Security Auditor Security Group
resource "azuread_group" "security_auditors" {
  display_name     = "SG-Villestar-Security-Auditors"
  description      = "Read-only access to Villestar infrastructure"
  security_enabled = true
}

# Assign Network Contributor
resource "azurerm_role_assignment" "network_admins" {
  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Network Contributor"
  principal_id         = azuread_group.network_admins.object_id
  principal_type       = "Group"
}

# Assign Reader
resource "azurerm_role_assignment" "security_auditors" {
  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.security_auditors.object_id
  principal_type       = "Group"
}

# Retrieve the currently authenticated Entra ID identity
data "azuread_client_config" "current" {}

# Manage Security Auditors group membership
resource "azuread_group_member" "security_auditors" {
  group_object_id  = azuread_group.security_auditors.object_id
  member_object_id = data.azuread_client_config.current.object_id
}