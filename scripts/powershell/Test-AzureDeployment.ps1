# Stop execution when a PowerShell error occurs.
$ErrorActionPreference = "Stop"

# Verify Azure CLI and authentication
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI is not installed or is not available in PATH."
}
$AzureAccount = az account show --output json
if ($LASTEXITCODE -ne 0) {
    throw "Not logged into Azure. Run az login first."
}
$AzureAccount = $AzureAccount | ConvertFrom-Json
Write-Host "`nAzure authentication successful." -ForegroundColor Green
Write-Host "Subscription: $($AzureAccount.name)"
Write-Host "Tenant ID: $($AzureAccount.tenantId)"

# Verify the subscription
$ExpectedSubscriptionId = "76a017db-1231-4e29-92ed-0129ab8547e1"
if ($AzureAccount.id -ne $ExpectedSubscriptionId) {
    throw "Incorrect Azure subscription. Deployment check stopped."
}
Write-Host "Correct Azure subscription confirmed." -ForegroundColor Green


# Verify the resource group
$ResourceGroup = "rg-villestar-lab"
$ResourceGroupCheck = az group exists --name $ResourceGroup
if ($ResourceGroupCheck -ne "true") {
    throw "Resource group '$ResourceGroup' was not found."
}
Write-Host "Resource group confirmed: $ResourceGroup" -ForegroundColor Green

# deployment confirmation
$Confirmation = Read-Host "`nType YES to confirm the deployment checks"
if ($Confirmation -cne "YES") {
    throw "Deployment checks cancelled by user."
}
Write-Host "`nAll Azure deployment safeguards passed." -ForegroundColor Green