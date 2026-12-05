
# ==========================================
# AZURE KEY VAULT
# ==========================================

resource "azurerm_key_vault" "main" {
  name                = "kv-villestar-lab-unique"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name

  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name                      = "standard"
  public_network_access_enabled = true
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 7

  tags = {
    project     = "Villestar Infrastructure"
    environment = "lab"
    managed_by  = "terraform"
  }
}

resource "azurerm_management_lock" "keyvault" {
  name       = "villestar-keyvault-lock"
  scope      = azurerm_key_vault.main.id
  lock_level = "CanNotDelete"
  notes      = "Prevents accidental deletion of the Villestar Key Vault."
}

resource "azurerm_role_assignment" "app_keyvault_reader" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app_identity.principal_id
  principal_type       = "ServicePrincipal"
}
