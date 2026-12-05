
# ==========================================
# MANAGED IDENTITY
# ==========================================

resource "azurerm_user_assigned_identity" "app_identity" {
  name                = "id-villestar-app"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    project     = "Villestar Infrastructure"
    environment = "lab"
    managed_by  = "terraform"
  }
}
