resource "azurerm_log_analytics_workspace" "villestar" {
  name                = "law-villestar-prod"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = {
    project     = "Villestar Infrastructure"
    environment = "lab"
    managed_by  = "terraform"
  }
}

resource "azurerm_management_lock" "log_analytics" {
  name       = "villestar-log-analytics-lock"
  scope      = azurerm_log_analytics_workspace.villestar.id
  lock_level = "CanNotDelete"
  notes      = "Prevents accidental deletion of the Villestar Log Analytics workspace."
}

# -----------------------------------------
# KEY VAULT DIAGNOSTIC SETTINGS
# -----------------------------------------

data "azurerm_monitor_diagnostic_categories" "key_vault" {
  resource_id = azurerm_key_vault.main.id
}

resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-keyvault-villestar"
  target_resource_id         = azurerm_key_vault.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.villestar.id

  enabled_log {
    category = "AuditEvent"
  }
}

# -----------------------------------------
# STORAGE DIAGNOSTIC CATEGORIES
# -----------------------------------------

data "azurerm_monitor_diagnostic_categories" "storage" {
  resource_id = "${azurerm_storage_account.terraform_state.id}/blobServices/default"
}

# -----------------------------------------
# STORAGE DIAGNOSTIC SETTINGS
# -----------------------------------------

resource "azurerm_monitor_diagnostic_setting" "storage" {
  name                       = "diag-storage-villestar"
  target_resource_id         = "${azurerm_storage_account.terraform_state.id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.villestar.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }

  enabled_metric {
    category = "Transaction"
  }
}

# -----------------------------------------
# AZURE MONITOR ACTION GROUP
# -----------------------------------------

resource "azurerm_monitor_action_group" "villestar" {
  name                = "ag-villestar-alerts"
  resource_group_name = data.azurerm_resource_group.main.name
  short_name          = "villestar"

  email_receiver {
    name          = "admin"
    email_address = "tafari.dixon@gmail.com"
  }

  tags = {
    project     = "Villestar Infrastructure"
    environment = "lab"
    managed_by  = "terraform"
  }
}

# -----------------------------------------
# KEY VAULT AVAILABILITY ALERT
# -----------------------------------------

resource "azurerm_monitor_metric_alert" "keyvault_availability" {
  name                = "alert-keyvault-availability"
  resource_group_name = data.azurerm_resource_group.main.name

  description = "Alerts when Key Vault availability drops below 99 percent."
  severity    = 2
  enabled     = true
  scopes      = [azurerm_key_vault.main.id]
  frequency   = "PT5M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.KeyVault/vaults"
    metric_name      = "Availability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 99
  }

  action {
    action_group_id = azurerm_monitor_action_group.villestar.id
  }
}

# -----------------------------------------
# RESOURCE GROUP DELETION ALERT
# -----------------------------------------

resource "azurerm_monitor_activity_log_alert" "resource_group_deletion" {
  name                = "alert-resource-group-deletion"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = "global"
  scopes              = [data.azurerm_subscription.current.id]

  description = "Alerts when an Azure resource group is deleted."

  criteria {
    category       = "Administrative"
    operation_name = "Microsoft.Resources/subscriptions/resourceGroups/delete"
  }

  action {
    action_group_id = azurerm_monitor_action_group.villestar.id
  }

  tags = {
    project     = "Villestar Infrastructure"
    environment = "lab"
    managed_by  = "terraform"
  }
}