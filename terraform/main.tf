# Existing resource group
resource "azurerm_resource_group" "villestar" {
  name     = "rg-villestar-lab"
  location = var.location

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "villestar"
  }
}

# Management lock to prevent accidental deletion of the resource group
resource "azurerm_management_lock" "resource_group" {
  name       = "villestar-resource-group-lock"
  scope      = azurerm_resource_group.villestar.id
  lock_level = "CanNotDelete"
  notes      = "Prevents accidental deletion of the Villestar lab resource group."
}

# Generate a unique storage account suffix
resource "random_string" "storage_suffix" {
  length  = 8
  upper   = false
  special = false
  numeric = true
}

# Storage account for Terraform remote state
resource "azurerm_storage_account" "terraform_state" {
  name                     = "villestar${random_string.storage_suffix.result}"
  resource_group_name      = azurerm_resource_group.villestar.name
  location                 = azurerm_resource_group.villestar.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  local_user_enabled              = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Terraform State Storage"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Management lock to prevent accidental deletion of the storage account
resource "azurerm_management_lock" "terraform_state" {
  name       = "villestar-state-storage-lock"
  scope      = azurerm_storage_account.terraform_state.id
  lock_level = "CanNotDelete"
  notes      = "Protects the Terraform remote state storage account from accidental deletion."
}

# Private container for Terraform state
resource "azurerm_storage_container" "terraform_state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.terraform_state.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

# Allows Azure account to read and update state blobs
data "azurerm_client_config" "current" {}
data "azurerm_subscription" "current" {}

resource "azurerm_role_assignment" "terraform_state_access" {
  scope                = azurerm_storage_account.terraform_state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
  principal_type       = "User"
}

