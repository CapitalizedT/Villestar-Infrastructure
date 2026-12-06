# Stop the script whenever a command fails.
$ErrorActionPreference = "Stop"

# Define the Terraform project directory.
$TerraformDirectory = Join-Path $PSScriptRoot "../../terraform"

# Move into the Terraform directory.
Set-Location $TerraformDirectory

# Confirm Terraform is installed.
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform is not installed or is not available in PATH."
}

# Initialize Terraform.
terraform init -backend=false

# Check Terraform formatting.
terraform fmt -check -recursive

# Validate the Terraform configuration.
terraform validate

Write-Host "Terraform checks completed successfully." -ForegroundColor Green