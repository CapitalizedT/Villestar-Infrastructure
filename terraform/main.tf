
resource "azurerm_resource_group" "villestar" {
  name     = "rg-villestar-lab"
  location = var.location

  tags = {
    Project     = "villestar"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
