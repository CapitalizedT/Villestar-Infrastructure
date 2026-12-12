# Villestar Infrastructure
## Enterprise Cloud Infrastructure Engineering Lab

A hands-on Azure infrastructure engineering project built with Terraform, demonstrating enterprise-style cloud networking, identity and access management, security controls, monitoring, automation, and cloud operations.

The project focuses on designing, deploying, validating, and documenting cloud infrastructure using Infrastructure as Code (IaC).

## Table of Contents

- [Project Objectives](#project-objectives)
- [Technology Stack](#technology-stack)
- [Live Dashboard](#live-dashboard)
- [Architecture and Data Flow](#architecture-and-data-flow)
- [Infrastructure Components](#infrastructure-components)
- [Project Phases](#project-phases)
- [Automation and CI/CD](#automation-and-cicd)
- [Security Architecture](#security-architecture)
- [Repository Structure](#repository-structure)
- [Project Status](#project-status)
- [Project Screenshots](#project-screenshots)
- [Future Enhancements](#future-enhancements)
- [Project Goals](#project-goals)

---

## Project Objectives

- Design and deploy enterprise-style Azure network architecture.
- Implement network segmentation using virtual networks, subnets, and Network Security Groups.
- Provision cloud infrastructure using Terraform.
- Configure identity and access management through Microsoft Entra ID.
- Implement Azure security controls and resource protection.
- Configure monitoring, diagnostics, and logging.
- Automate infrastructure validation and administrative tasks using PowerShell and Azure CLI.
- Develop a live dashboard for Azure infrastructure visibility.
- Implement continuous integration and deployment using GitHub Actions.

## Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure platform |
| Terraform | Infrastructure as Code |
| Azure CLI | Azure resource administration |
| Azure Functions | Serverless API backend |
| Azure Static Web Apps | Dashboard hosting |
| Python | Backend API development |
| JavaScript | Dashboard functionality and API integration |
| HTML / CSS | Dashboard interface |
| Microsoft Entra ID | Identity and access management |
| Managed Identities | Passwordless Azure authentication |
| Azure RBAC | Resource access control |
| Azure Monitor | Infrastructure monitoring |
| Log Analytics | Centralized logging and diagnostics |
| Git | Version control |
| GitHub | Source control and project documentation |
| GitHub Actions | Continuous integration and deployment |

## Live Dashboard

**Production Dashboard:**

[Villestar Infrastructure Dashboard](https://proud-ground-0e0c87d0f.6.azurestaticapps.net)

The dashboard provides a live, read-only overview of the Azure lab environment.

### Dashboard Capabilities

- Total Azure resource count.
- Resource group inventory summary.
- Resource category breakdown.
- Virtual network and subnet counts.
- Network Security Group counts.
- Log Analytics workspace count.
- Metric alert count.
- Activity Log alert count.
- Action group count.
- API connection and refresh status.

The dashboard retrieves current infrastructure information through a separately deployed Azure Functions backend.

The public dashboard exposes aggregate infrastructure information rather than detailed resource inventory, network configurations, or security rule definitions.

## Architecture and Data Flow

The dashboard uses a decoupled frontend and backend architecture.

### Frontend — Azure Static Web Apps

- Hosts the HTML, CSS, and JavaScript dashboard.
- Provides the user interface.
- Makes HTTPS requests to the Azure Functions API.
- Uses the Free hosting tier.

### Backend — Azure Functions

- Hosts the Python API.
- Authenticates to Azure using a system-assigned managed identity.
- Retrieves infrastructure information through Azure management SDKs.
- Returns sanitized aggregate information through a public summary endpoint.
- Provides a separate protected endpoint for detailed resource inventory.

### Identity and Access

- System-assigned managed identity.
- Azure RBAC Reader role.
- Reader permissions scoped to the `rg-villestar-lab` resource group.

### Azure Management

- Azure Resource Manager.
- Azure Resource Management SDK.
- Azure Network Management SDK.
- Azure Monitor Management SDK.

### Data Flow

1. A user opens the public dashboard.
2. The frontend sends an HTTPS request to the Azure Functions public summary endpoint.
3. Azure Functions authenticates to Azure using its managed identity.
4. The backend retrieves infrastructure information within its authorized resource group.
5. The API calculates aggregate resource and monitoring counts.
6. The sanitized JSON response is returned to the dashboard.
7. JavaScript updates the dashboard with the latest information.

## Infrastructure Components

### Networking

- Azure Virtual Network
- Segmented subnets
- Network Security Groups
- Route Tables
- Private DNS Zone

### Identity and Access Management

- Microsoft Entra ID
- Azure Role-Based Access Control (RBAC)
- User-assigned managed identity for infrastructure workloads
- System-assigned managed identity for the dashboard API
- Key Vault Secrets User role assignment

### Security

- Azure Key Vault
- Azure Policy assignments
- Resource locks
- Terraform lifecycle protection
- Network security rules
- Least-privilege access assignments

### Monitoring

- Log Analytics Workspace
- Diagnostic Settings
- Azure Activity Log Alerts
- Metric Alerts
- Action Groups
- Azure Monitor integration

### Automation

- PowerShell infrastructure validation
- Azure CLI resource inventory
- Azure deployment preflight checks
- Terraform formatting and validation
- GitHub Actions workflows
- Automated dashboard deployment

## Project Phases

| Phase | Focus | Status |
|---|---|---|
| 1 | Foundation and Network Infrastructure | Implemented |
| 2 | Identity and Access Management | Implemented |
| 3 | Monitoring and Diagnostics | Implemented |
| 4 | Infrastructure Validation and Review | Implemented |
| 5 | Security Hardening | Implemented |
| 6 | Automation and Configuration Management | Implemented |
| 7 | Live Infrastructure Dashboard | Implemented |

## Automation and CI/CD

The project uses GitHub Actions to automate repository validation and dashboard deployment.

### Terraform Validation

The Terraform validation workflow performs automated checks on infrastructure configuration.

Current capabilities include:

- Terraform formatting checks.
- Terraform initialization.
- Terraform validation.
- Automated GitHub Actions execution.

The workflow validates infrastructure configuration but does not automatically apply Terraform changes to Azure.

### Dashboard Deployment

The dashboard deployment workflow is located at:

`.github/workflows/deploy-dashboard.yml`

The workflow uses:

- GitHub Actions.
- Azure Static Web Apps deployment action.
- GitHub repository secrets.
- Azure Static Web Apps deployment credentials.

When dashboard files are updated and pushed to the `main` branch, GitHub Actions deploys the frontend to the existing Azure Static Web App.

The workflow:

1. Checks out the repository.
2. Prepares the dashboard frontend files.
3. Excludes the separate Python API source directory.
4. Deploys the frontend to Azure Static Web Apps.

Manual execution is also supported through GitHub Actions.

The Azure Function backend is deployed independently.

### Deployment Authentication

The Azure Static Web Apps deployment token is stored as a GitHub Actions repository secret:

`AZURE_STATIC_WEB_APPS_API_TOKEN`

The deployment credential is not stored directly in the workflow source code.

## Security Architecture

Security is implemented through identity-based access, scoped permissions, and separation of frontend and backend responsibilities.

### Managed Identity

The Azure Function App uses a system-assigned managed identity to authenticate to Azure without storing application credentials in application code.

### Role-Based Access Control

The Function App identity has the Reader role at the `rg-villestar-lab` resource group scope.

This limits the backend's Azure resource visibility to the resource group it needs to monitor.

### API Security

- The public API returns aggregate infrastructure information.
- Detailed inventory remains protected by a Function key.
- Function keys are not embedded in public frontend JavaScript.
- HTTPS is used for API communication.
- CORS is configured for the production dashboard and local development origin.

### Deployment Security

- Deployment credentials are stored in GitHub repository secrets.
- The Static Web Apps deployment is managed through GitHub Actions.
- Infrastructure source code and application deployment are handled separately.

# Repository Structure

```text
Villestar-Infrastructure/
├── .github
│   └── workflows
│       ├── azure-static-web-apps-proud-ground-0e0c87d0f.yml
│       ├── deploy-dashboard.yml
│       ├── terraform-validation.yml
│       └── update-repository-structure.yml
├── architecture
│   └── azure-architecture.md
├── dashboard
│   ├── api
│   │   ├── .azurite
│   │   │   └── debug.log
│   │   ├── .funcignore
│   │   ├── .gitignore
│   │   ├── function_app.py
│   │   ├── host.json
│   │   └── requirements.txt
│   ├── assets
│   │   └── logo.svg
│   ├── data
│   │   └── infrastructure.json
│   ├── favicon.svg
│   ├── index.html
│   ├── README.md
│   ├── script.js
│   └── style.css
├── documents
│   ├── phase-1-network-validation.md
│   ├── phase-2-iam.md
│   ├── phase-2.1-iam-validation.md
│   ├── phase-3-monitoring-validation.md
│   ├── phase-4-backup-recovery.md
│   ├── phase-5-security-assessment.md
│   ├── phase-6-automation.md
│   └── phase-7-dashboard.md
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
│   ├── live-dashboard
│   │   └── web-app.png
│   ├── monitoring
│   │   ├── alert-rules.png
│   │   ├── diagnostic-settings.png
│   │   └── log-anlaytics.png
│   └── web-dashboard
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
├── .gitignore
└── README.md
```

## Project Status

The project has implemented its six foundational infrastructure phases and an additional live infrastructure dashboard.

The current environment includes:

- Terraform-managed Azure infrastructure.
- Virtual networking and segmented subnets.
- Identity and access management.
- Azure security and resource protection controls.
- Monitoring and diagnostics.
- Infrastructure validation and automation.
- A live Azure infrastructure dashboard.
- A serverless Python API backend.
- GitHub Actions dashboard deployment.

The dashboard and API have been deployed and verified against the Azure environment.

Application workloads and additional compute infrastructure remain future enhancements.

## Project Screenshots

Project screenshots and deployment evidence are maintained in the `snapshots/` directory.

[View Project Screenshots](snapshots/)

## Future Enhancements

- Deploy sample Azure workloads.
- Demonstrate managed identity authentication with additional workloads.
- Develop automated Terraform planning through GitHub Actions.
- Implement secure Azure authentication using GitHub Actions OIDC.
- Expand infrastructure architecture diagrams.
- Expand operational monitoring and validation.
- Add additional dashboard visualizations and infrastructure health indicators.
- Implement additional security and governance validation.
- Automate backend deployment through GitHub Actions.

## Project Goals

Villestar Infrastructure serves as a practical demonstration of cloud infrastructure engineering skills, emphasizing:

- Infrastructure as Code.
- Microsoft Azure administration.
- Cloud networking and segmentation.
- Identity and access management.
- Security engineering.
- Monitoring and observability.
- Serverless application development.
- Infrastructure automation.
- CI/CD and deployment practices.

The project demonstrates the ability to design, deploy, secure, monitor, and document an integrated Azure infrastructure environment using modern cloud engineering practices.