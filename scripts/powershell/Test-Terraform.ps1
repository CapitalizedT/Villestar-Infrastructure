# Stop the script when a PowerShell command encounters an error.
$ErrorActionPreference = "Stop"

$TerraformDirectory = Join-Path $PSScriptRoot "../../terraform"
Set-Location $TerraformDirectory

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform is not installed or is not available in PATH."
}

# Create a reusable function for running Terraform commands.
function Invoke-TerraformCheck {
    param (
        [string]$Step,
        [string[]]$Arguments
    )

    Write-Host "`nRunning: $Step" -ForegroundColor Cyan

    & terraform @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Step failed with exit code $LASTEXITCODE."
    }
    Write-Host "$Step passed." -ForegroundColor Green
}

# Initialize Terraform without connecting to Azure.
Invoke-TerraformCheck -Step "Terraform Init" -Arguments @("init", "-backend=false")
Invoke-TerraformCheck -Step "Terraform Format" -Arguments @("fmt", "-check", "-recursive")
Invoke-TerraformCheck -Step "Terraform Validate" -Arguments @("validate")
Write-Host "`nAll Terraform checks completed successfully." -ForegroundColor Green
