# Villestar Infrastructure
## Enterprise Cloud Infrastructure Engineering Lab

A hands-on Azure infrastructure engineering project built with Terraform, demonstrating enterprise-style cloud networking, identity and access management, security controls, monitoring, and automation.

The project focuses on designing, deploying, validating, and documenting cloud infrastructure using Infrastructure as Code (IaC).

## Table of Contents

- [Project Objectives](#project-objectives)
- [Technology Stack](#technology-stack)
- [Website](#website)
- [Infrastructure Components](#infrastructure-components)
- [Project Phases](#project-phases)
- [Automation and CI/CD](#automation-and-cicd)
- [Repository Structure](#repository-structure)
- [Project Status](#project-status)
- [Project Screenshots](#project-screenshots)
- [Future Enhancements](#future-enhancements)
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
- Develop and deploy a web-based infrastructure dashboard.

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
| HTML | Dashboard structure |
| CSS | Dashboard styling and responsive design |
| JavaScript | Dashboard functionality |
| JSON | Structured infrastructure data |

## Website

Villestar Infrastructure includes a deployed web-based infrastructure dashboard that provides a centralized view of the Azure environment.

The dashboard presents infrastructure information, resource inventory, and deployment status through a responsive web interface.

**Features:**
- Infrastructure overview and resource inventory.
- Azure resource information.
- Centralized infrastructure visibility.
- Responsive web interface.
- Structured infrastructure data presentation.

**Website:** [Visit Villestar Infrastructure Dashboard](http://127.0.0.1:5500/dashboard/)

**Dashboard Documentation:** [View Dashboard README](dashboard/README.md)

**Source Code:** [View Dashboard Source](dashboard/)

## Infrastructure Components

### Architecture Documentation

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
| 7 | Web Dashboard Development and Deployment | Implemented |

### Phase 7: Web Dashboard Development and Deployment

Developed and deployed a web-based infrastructure dashboard to provide centralized visibility into the Villestar Azure environment.

**Implementation:**
- Built a responsive dashboard using HTML, CSS, and JavaScript.
- Created structured JSON data for infrastructure information.
- Implemented dashboard components for displaying Azure resource information.
- Added branding and visual assets.
- Organized dashboard source code and documentation within the project repository.
- Deployed the dashboard as a publicly accessible website.

**Project Location:** `dashboard/`

**Dashboard Documentation:** [View Dashboard README](dashboard/README.md)

**Live Website:** [Visit Villestar Infrastructure Dashboard](YOUR-WEBSITE-URL)

## Automation and CI/CD

The project includes:

- PowerShell scripts for Terraform initialization, formatting, and validation.
- Azure CLI integration for resource inventory.
- Azure subscription and resource group verification.
- Deployment preflight checks to reduce configuration mistakes.
- GitHub Actions workflow for automated Terraform formatting and validation.

The current GitHub Actions workflow performs continuous integration checks only. It does not authenticate to Azure, execute Terraform plans, or deploy infrastructure.

## Repository Structure

```text
Villestar-Infrastructure/
├── .github/
│   └── workflows/
│       ├── terraform-validation.yml
│       └── update-repository-structure.yml
├── architecture/
│   └── azure-architecture.md
├── dashboard/
│   ├── assets/
│   │   └── logo.svg
│   ├── data/
│   │   └── infrastructure.json
│   ├── favicon.svg
│   ├── index.html
│   ├── README.md
│   ├── script.js
│   └── style.css
├── documents/
│   ├── phase-1-network-validation.md
│   ├── phase-2-iam.md
│   ├── phase-2.1-iam-validation.md
│   ├── phase-3-monitoring-validation.md
│   ├── phase-4-backup-recovery.md
│   ├── phase-5-security-assessment.md
│   └── phase-6-automation.md
├── scripts/
│   └── powershell/
│       ├── Get-VillestarResources.ps1
│       ├── Test-AzureDeployment.ps1
│       ├── Test-Terraform.ps1
│       └── Update-RepositoryStructure.ps1
├── snapshots/
│   ├── automation/
│   ├── azure/
│   ├── ci-cd/
│   └── monitoring/
├── terraform/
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
├── .gitignore
└── README.md
```

## Project Screenshots

Visual documentation of the infrastructure, automation, monitoring, and CI/CD implementation is available below.

[View Project Screenshots](snapshots/)

## Project Status

All seven foundational project phases have been implemented and documented.

The project currently includes:

- Enterprise-style Azure infrastructure provisioned through Terraform.
- Network segmentation and security controls.
- Identity and access management.
- Monitoring and diagnostic configurations.
- Infrastructure validation and automation.
- GitHub Actions continuous integration.
- A deployed web-based infrastructure dashboard.

The core infrastructure engineering lab is complete. Additional workload deployments and advanced CI/CD capabilities remain potential future improvements.

## Future Enhancements

- Deploy sample Azure workloads.
- Demonstrate managed identity authentication with an actual workload.
- Develop automated Terraform planning through GitHub Actions.
- Implement secure Azure authentication using GitHub Actions OIDC.
- Expand operational monitoring and validation.

## Project Goals

Villestar Infrastructure serves as a practical demonstration of cloud infrastructure engineering skills, emphasizing Infrastructure as Code, Azure administration, security, automation, web development, and operational practices.