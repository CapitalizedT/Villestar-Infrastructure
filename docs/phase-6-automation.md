
# Phase 6: Automation and Configuration Management

## 1. Overview

Phase 6 introduces automation and configuration management capabilities into the Villestar Infrastructure project.

The objective is to reduce repetitive manual tasks, standardize Terraform validation, automate infrastructure checks, and establish safeguards before infrastructure deployment.

This phase introduces PowerShell automation, GitHub Actions continuous integration, and Azure CLI integration.

### Objectives

- Automate Terraform initialization, formatting, and validation.
- Implement automated Terraform checks through GitHub Actions.
- Use Azure CLI to inventory deployed resources.
- Verify Azure authentication and subscription context.
- Introduce deployment safeguards to reduce configuration mistakes.
- Document repeatable infrastructure workflows.


## 2. PowerShell Automation

PowerShell scripts were introduced to standardize infrastructure validation and automate Azure environment checks.

### 2.1 Terraform Validation

**File:** `scripts/powershell/Test-Terraform.ps1`

Automates the following Terraform operations:

- Terraform initialization using `terraform init -backend=false`.
- Terraform formatting verification using `terraform fmt -check -recursive`.
- Terraform configuration validation using `terraform validate`.
- Error handling through Terraform exit codes.

The script stops execution when a Terraform operation fails and identifies the failed validation step.

### 2.2 Azure Resource Inventory

**File:** `scripts/powershell/Get-VillestarResources.ps1`

Uses Azure CLI to:

- Verify Azure CLI installation.
- Confirm an authenticated Azure session.
- Display the active subscription and tenant.
- Retrieve resources from `rg-villestar-lab`.
- Display resource names, types, and locations.
- Report the total number of resources found.

This script performs read-only resource inventory operations.

### 2.3 Azure Deployment Safeguards

**File:** `scripts/powershell/Test-AzureDeployment.ps1`

Introduces pre-deployment checks to:

- Verify Azure CLI installation.
- Confirm Azure authentication.
- Validate the active Azure subscription.
- Confirm the existence of the target resource group.
- Require explicit user confirmation before reporting successful checks.

These safeguards help reduce the risk of operating against an unintended Azure environment. The script does not execute Terraform plan or apply operations.

## 3. GitHub Actions Continuous Integration

**File:** `.github/workflows/terraform-validation.yml`

GitHub Actions automates Terraform validation whenever code is pushed to the `main` branch or a pull request targets `main`.

### Workflow Steps

1. **Checkout Repository:** Downloads the repository contents into the GitHub Actions runner.
2. **Setup Terraform:** Installs Terraform using the official HashiCorp setup action.
3. **Terraform Init:** Initializes the Terraform configuration using `terraform init -backend=false`.
4. **Terraform Format:** Checks whether Terraform files follow the required formatting standards.
5. **Terraform Validate:** Verifies that the Terraform configuration is syntactically valid and internally consistent.

### Validation Results

The workflow successfully completed after correcting Terraform formatting issues in `policy.tf`.

This provides automated validation of infrastructure code without requiring a local execution of the validation script.

### Deployment Scope

The workflow is limited to continuous integration and validation. It does not authenticate to Azure, execute `terraform plan`, or run `terraform apply`.

Infrastructure deployments remain a separate, manually controlled process.

## 4. Standard Automation Workflow

The Villestar Infrastructure project uses a repeatable workflow to validate infrastructure code and reduce deployment mistakes.

### Development Workflow

1. **Modify Infrastructure Code:** Make changes to Terraform configuration files in the `terraform/` directory.
2. **Run Local Validation:** Execute `Test-Terraform.ps1` to initialize Terraform, check formatting, and validate the configuration.
3. **Review Changes:** Use Git to inspect modified files and confirm that only intended changes are included.
4. **Commit and Push:** Commit the reviewed changes and push them to the GitHub repository.
5. **Automated Validation:** GitHub Actions runs the Terraform validation workflow after the push or pull request.

### Infrastructure Deployment Workflow

When infrastructure changes are ready for deployment:

1. Confirm the active Azure subscription.
2. Verify the target resource group.
3. Run the Azure deployment preflight script.
4. Execute `terraform plan` and review the proposed changes.
5. Apply changes only after reviewing and approving the plan.

This separates code validation from infrastructure deployment and helps prevent unintended changes to Azure resources.

## 5. Security Considerations and Limitations

### 5.1 Terraform Validation

The local PowerShell validation script and GitHub Actions workflow verify Terraform formatting and configuration validity.

These checks do not guarantee that a deployment will succeed or that the resulting infrastructure is secure.

### 5.2 Azure Authentication

Azure CLI scripts rely on an authenticated Azure session. The deployment preflight script checks the active subscription and target resource group before reporting successful checks.

The script does not execute Terraform deployment commands or enforce deployment approval.

### 5.3 Deployment Controls

Terraform plan and apply operations remain manual. Proposed infrastructure changes must be reviewed before applying them.

GitHub Actions currently does not have Azure deployment credentials or permissions.

### 5.4 Operational Limitations

- The resource inventory script performs read-only operations.
- The deployment preflight script does not deploy or modify Azure resources.
- The GitHub Actions workflow performs validation only.
- No workload connectivity or application functionality tests are performed because the lab does not currently contain deployed workloads.

### 5.5 Cost Considerations

The automation uses local PowerShell scripts, Azure CLI, Terraform, and GitHub-hosted workflow runners. It does not introduce additional Azure compute workloads.

The project continues to prioritize low-cost infrastructure operations.

## 6. Conclusion

Phase 6 established an automation foundation for the Villestar Infrastructure project.

The phase introduced:

- PowerShell automation for Terraform validation.
- Azure CLI integration for resource inventory.
- Azure environment and deployment preflight checks.
- GitHub Actions continuous integration for automated Terraform validation.
- A documented workflow for reviewing and managing infrastructure changes.

These improvements reduce repetitive manual work, improve consistency, and establish safeguards around infrastructure operations.

The automation framework provides a foundation for future enhancements, including automated Terraform planning, secure Azure authentication through GitHub Actions, and controlled deployment pipelines.

**Phase 6 Status:** Automation and configuration management foundation established.