# Stop execution when a PowerShell error occurs.
$ErrorActionPreference = "Stop"

# Confirm Azure CLI is installed and available in PATH.
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI is not installed or is not available in PATH."
}
Write-Host "Azure CLI is installed." -ForegroundColor Green

# Retrieve the currently authenticated Azure account.
$AzureAccount = az account show --output json
if ($LASTEXITCODE -ne 0) {
    throw "Not logged into Azure. Run az login first."
}
$AzureAccount = $AzureAccount | ConvertFrom-Json

Write-Host "`nAzure authentication successful." -ForegroundColor Green
Write-Host "Subscription: $($AzureAccount.name)"
Write-Host "Tenant ID: $($AzureAccount.tenantId)"

$ResourceGroup = "rg-villestar-lab"

Write-Host "`nRetrieving Villestar resources..." -ForegroundColor Cyan

# Retrieve all resources in the specified resource group.
$Resources = az resource list `
    --resource-group $ResourceGroup `
    --output json

if ($LASTEXITCODE -ne 0) {
    throw "Failed to retrieve Azure resources."
}

$Resources = $Resources | ConvertFrom-Json

Write-Host "`nVillestar Azure Resource Inventory" -ForegroundColor Cyan

$Resources |
    Select-Object name, type, location |
    Format-Table -AutoSize

Write-Host "Total resources found: $($Resources.Count)" -ForegroundColor Green
Write-Host "`nAzure resource inventory completed." -ForegroundColor Green