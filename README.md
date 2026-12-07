# Villestar Infrastructure
## Enterprise Cloud Infrastructure Engineering Lab

A hands-on Azure infrastructure engineering project built with Terraform, demonstrating enterprise-style cloud networking, identity and access management, security controls, monitoring, and automation.

The project focuses on designing, deploying, validating, and documenting cloud infrastructure using Infrastructure as Code (IaC).

## Table of Contents

- [Project Objectives](#project-objectives)
- [Technology Stack](#technology-stack)
- [Infrastructure Components](#infrastructure-components)
- [Project Phases](#project-phases)
- [Automation and CI/CD](#automation-and-cicd)
- [Repository Structure](#repository-structure)
- [Project Status](#project-status)
- [Future Enhancements](#future-enhancements)
- [Project Screenshots](#project-screenshots)
- [Project Goals](#project-goals)

## Project Objectives

- Design and deploy enterprise-style Azure network architecture.
- Implement network segmentation using virtual networks, subnets, and Network Security Groups.
- Provision cloud infrastructure using Terraform.
- Configure identity and access management through Microsoft Entra ID.
- Implement Azure security controls and resource protection.
- Configure monitoring, diagnostics, and logging.
- Automate infrastructure validation and administrative tasks using PowerShell and Azure CLI.
- Implement continuous integration using GitHub Actions.

## Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure platform |
| Terraform | Infrastructure as Code |
| Azure CLI | Azure resource administration |
| PowerShell | Infrastructure automation |
| Microsoft Entra ID | Identity and access management |
| Git | Version control |
| GitHub | Source control and project documentation |
| GitHub Actions | Continuous integration and Terraform validation |

## Infrastructure Components

## Architecture Documentation

The Azure infrastructure architecture, including networking, identity, security, and monitoring components, is documented here:

[View Azure Architecture](architecture/azure-architecture.md)

### Networking
- Azure Virtual Network
- Segmented subnets
- Network Security Groups
- Route Tables
- Private DNS Zone

### Identity and Access Management
- Microsoft Entra ID Security Groups
- Azure Role-Based Access Control (RBAC)
- User-Assigned Managed Identity
- Key Vault Secrets User Role Assignment

### Security
- Azure Key Vault
- Azure Policy Assignments
- Resource Locks
- Terraform Lifecycle Protection
- Network Security Rules

### Monitoring
- Log Analytics Workspace
- Diagnostic Settings
- Azure Activity Log Alerts

### Automation
- PowerShell Infrastructure Validation
- Azure CLI Resource Inventory
- Azure Deployment Preflight Checks
- GitHub Actions Terraform Validation

## Project Phases

| Phase | Focus | Status |
|---|---|---|
| 1 | Foundation and Network Infrastructure | Implemented |
| 2 | Identity and Access Management | Implemented |
| 3 | Monitoring and Diagnostics | Implemented |
| 4 | Infrastructure Validation and Review | Implemented |
| 5 | Security Hardening | Implemented |
| 6 | Automation and Configuration Management | Implemented |

## Automation and CI/CD

The project includes:

- PowerShell scripts for Terraform initialization, formatting, and validation.
- Azure CLI integration for resource inventory.
- Azure subscription and resource group verification.
- Deployment preflight checks to reduce configuration mistakes.
- GitHub Actions workflow for automated Terraform formatting and validation.

The current GitHub Actions workflow performs continuous integration checks only. It does not authenticate to Azure, execute Terraform plans, or deploy infrastructure.

# Repository Structure

```text
Villestar-Infrastructure/
├── .github
│   └── workflows
│       ├── terraform-validation.yml
│       └── update-repository-structure.yml
├── architecture
│   └── azure-architecture.md
├── scripts
│   └── powershell
│       ├── Get-VillestarResources.ps1
│       ├── Test-AzureDeployment.ps1
│       ├── Test-Terraform.ps1
│       └── Update-RepositoryStructure.ps1
├── snapshots
│   ├── automation
│   │   ├── deployment-safeguards.png
│   │   ├── powershell-scripts.png
│   │   └── terraform-validation.png
│   ├── azure
│   │   ├── azure-architecture.png
│   │   ├── iam-architecture.png
│   │   └── network-architecture.png
│   ├── ci-cd
│   │   ├── github-actions-success.png
│   │   └── github-actions-workflow.png
│   └── monitoring
│       ├── alert-rules.png
│       ├── diagnostic-settings.png
│       └── log-anlaytics.png
├── terraform
│   ├── .terraform.lock.hcl
│   ├── dns.tf
│   ├── iam.tf
│   ├── keyvault.tf
│   ├── main.tf
│   ├── managed-identity.tf
│   ├── monitoring.tf
│   ├── networking.tf
│   ├── nsg.tf
│   ├── outputs.tf
│   ├── policy.tf
│   ├── providers.tf
│   ├── routes.tf
│   └── variables.tf
├── validations
│   ├── phase-1-network-validation.md
│   ├── phase-2-iam.md
│   ├── phase-2.1-iam-validation.md
│   ├── phase-3-monitoring-validation.md
│   ├── phase-4-backup-recovery.md
│   ├── phase-5-security-assessment.md
│   └── phase-6-automation.md
├── .gitignore
└── README.md
```

## Project Screenshots

### Azure Architecture
![Azure Architecture](snapshots/azure/azure-architecture.png)

![Network Architecture](snapshots/azure/network-architecture.png)

![IAM Architecture](snapshots/azure/iam-architecture.png)

### Monitoring and Diagnostics
![Log Analytics](snapshots/monitoring/log-analytics.png)

![Azure Monitor Alerts](snapshots/monitoring/alert-rules.png)

![Diagnostic Settings](snapshots/monitoring/diagnostic-settings-overview.png)

### Automation
![Terraform Validation](snapshots/automation/terraform-validation.png)

![PowerShell Automation](snapshots/automation/powershell-scripts.png)

![Deployment Safeguards](snapshots/automation/deployment-safeguards.png)

### CI/CD
![GitHub Actions Workflow](snapshots/ci-cd/github-actions-workflow.png)

![GitHub Actions Success](snapshots/ci-cd/github-actions-success.png)

## Project Status

The six foundational project phases have been implemented and documented.

The lab currently focuses on cloud infrastructure, security, monitoring, and automation. Application workloads and compute deployment remain future enhancements.

## Future Enhancements

- Deploy sample Azure workloads.
- Demonstrate managed identity authentication with an actual workload.
- Develop automated Terraform planning through GitHub Actions.
- Implement secure Azure authentication using GitHub Actions OIDC.
- Create infrastructure architecture diagrams.
- Expand operational monitoring and validation.

## Project Goals

Villestar Infrastructure serves as a practical demonstration of cloud infrastructure engineering skills, emphasizing Infrastructure as Code, Azure administration, security, automation, and operational practices.
