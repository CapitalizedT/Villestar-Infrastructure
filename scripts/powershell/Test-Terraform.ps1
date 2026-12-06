# Stop the script when a PowerShell command encounters an error.
$ErrorActionPreference = "Stop"

# Define the Terraform project directory relative to this script.
$TerraformDirectory = Join-Path $PSScriptRoot "../../terraform"

# Move into the Terraform directory.
Set-Location $TerraformDirectory

# Confirm Terraform is installed and available in PATH.
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform is not installed or is not available in PATH."
}

# Create a reusable function for running Terraform commands.
function Invoke-TerraformCheck {
    param (
        [string]$Step,
        [string[]]$Arguments
    )

    # Display the name of the current check.
    Write-Host "`nRunning: $Step" -ForegroundColor Cyan

    # Execute Terraform with the supplied arguments.
    & terraform @Arguments

    # Check whether Terraform returned an error.
    if ($LASTEXITCODE -ne 0) {
        throw "$Step failed with exit code $LASTEXITCODE."
    }

    # Report that this individual check passed.
    Write-Host "$Step passed." -ForegroundColor Green
}

# Initialize Terraform without connecting to Azure.
Invoke-TerraformCheck -Step "Terraform Init" -Arguments @("init", "-backend=false")

# Check Terraform formatting without modifying files.
Invoke-TerraformCheck -Step "Terraform Format" -Arguments @("fmt", "-check", "-recursive")

# Validate the Terraform configuration.
Invoke-TerraformCheck -Step "Terraform Validate" -Arguments @("validate")

# Display the final success message.
Write-Host "`nAll Terraform checks completed successfully." -ForegroundColor Green
