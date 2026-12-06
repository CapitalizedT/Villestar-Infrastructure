# Stop execution when a PowerShell error occurs.
$ErrorActionPreference = "Stop"

# Confirm Azure CLI is installed and available in PATH.
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI is not installed or is not available in PATH."
}

# Display confirmation.
Write-Host "Azure CLI is installed." -ForegroundColor Green

# Retrieve the currently authenticated Azure account.
$AzureAccount = az account show --output json

# Check whether the Azure CLI command succeeded.
if ($LASTEXITCODE -ne 0) {
    throw "Not logged into Azure. Run az login first."
}

# Convert the returned JSON into a PowerShell object.
$AzureAccount = $AzureAccount | ConvertFrom-Json

# Display the active subscription.
Write-Host "`nAzure authentication successful." -ForegroundColor Green
Write-Host "Subscription: $($AzureAccount.name)"
Write-Host "Tenant ID: $($AzureAccount.tenantId)"

# Define the Azure resource group we want to inspect.
$ResourceGroup = "rg-villestar-lab"

# Display a message before retrieving resources.
Write-Host "`nRetrieving Villestar resources..." -ForegroundColor Cyan

# Retrieve all resources in the specified resource group.
$Resources = az resource list `
    --resource-group $ResourceGroup `
    --output json

# Check whether Azure CLI successfully retrieved the resources.
if ($LASTEXITCODE -ne 0) {
    throw "Failed to retrieve Azure resources."
}

# Convert the JSON response into PowerShell objects.
$Resources = $Resources | ConvertFrom-Json

# Display the resource inventory as a formatted table.
Write-Host "`nVillestar Azure Resource Inventory" -ForegroundColor Cyan

# Select the important properties for each resource.
$Resources |
    Select-Object name, type, location |
    Format-Table -AutoSize

# Display the total number of resources found.
Write-Host "Total resources found: $($Resources.Count)" -ForegroundColor Green

# Confirm the inventory completed successfully.
Write-Host "`nAzure resource inventory completed." -ForegroundColor Green