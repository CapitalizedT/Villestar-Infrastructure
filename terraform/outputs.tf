output "resource_group_name" {
  description = "Name of the Azure resource group"
  value       = azurerm_resource_group.villestar.name
}

output "resource_group_location" {
  description = "Azure region"
  value       = azurerm_resource_group.villestar.location
}
