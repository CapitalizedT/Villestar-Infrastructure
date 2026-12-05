resource "azurerm_resource_group_policy_assignment" "storage_https" {
  name                 = "villestar-storage-https"
  display_name         = "Require secure transfer for storage accounts"
  description          = "Audits storage accounts to ensure secure HTTPS transfer is enabled."
  resource_group_id    = data.azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
}

resource "azurerm_resource_group_policy_assignment" "storage_public_access" {
  name                 = "villestar-storage-public-access"
  display_name         = "Audit storage account public network access"
  description          = "Audits storage accounts that allow public network access."

  resource_group_id    = data.azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/b2982f36-99f2-4db5-8eff-283140c09693"

  parameters = jsonencode({
    effect = {
      value = "Audit"
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "keyvault_public_access" {
  name                 = "villestar-keyvault-public-access"
  display_name         = "Audit Key Vault public network access"
  description          = "Audits Key Vault resources that allow public network access."

  resource_group_id    = data.azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/405c5871-3e91-4644-8a63-58e19d68ff5b"

  parameters = jsonencode({
    effect = {
      value = "Audit"
    }
  })
}
