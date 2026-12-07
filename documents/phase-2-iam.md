# Phase 2: Identity and Access Management (IAM)

**Project:** Villestar Infrastructure  
**Cloud Provider:** Microsoft Azure  
**Infrastructure as Code:** Terraform  
**Identity Platform:** Microsoft Entra ID  
**Status:** Completed

---

## 1. Overview

Phase 2 focuses on implementing identity and access management within the Villestar Azure environment.

The goal is to establish controlled access to Azure resources using Microsoft Entra ID security groups, Azure Role-Based Access Control (RBAC), managed identities, and Azure Key Vault.

This phase also demonstrates passwordless authentication between an Azure workload and Azure Key Vault using a user-assigned managed identity.

## 2. Microsoft Entra ID Security Groups

Two security groups were created in Microsoft Entra ID to organize administrative access within the Villestar environment.

| Security Group | Purpose | Azure RBAC Role |
|---|---|---|
| `SG-Villestar-Network-Admins` | Manage network infrastructure | Network Contributor |
| `SG-Villestar-Security-Auditors` | Review and inspect Azure resources | Reader |

### Network Administrators

The `SG-Villestar-Network-Admins` security group was assigned the **Network Contributor** role at the resource group scope.

This role allows members to manage network resources, including virtual networks, subnets, network security groups, and route tables.

### Security Auditors

The `SG-Villestar-Security-Auditors` security group was assigned the **Reader** role at the resource group scope.

This provides read-only access, allowing members to inspect resource configurations without modifying or deleting resources.

### Access Control Design

Using security groups instead of assigning permissions to individual users makes access management easier to maintain.

Administrators can manage permissions by adding or removing users from the appropriate groups.

## 3. Azure Managed Identity

A user-assigned managed identity was deployed to provide Azure workloads with an identity independent of user accounts.

**Resource Name:** `id-villestar-app`  
**Resource Type:** Azure User-Assigned Managed Identity

### Purpose

Managed identities allow Azure resources to authenticate to other Azure services without storing usernames, passwords, or application secrets in configuration files.

The identity can be assigned to supported Azure workloads and granted specific permissions through Azure RBAC.

### Key Vault Integration

The managed identity was granted the **Key Vault Secrets User** role at the Key Vault scope.

This allows the identity to retrieve secrets stored in the vault without granting it administrative permissions over the vault.

## 4. Azure Key Vault

An Azure Key Vault was deployed to securely store application secrets.

**Resource Name:** `kv-villestar-lab-unique`  
**SKU:** Standard  
**Authorization Model:** Azure RBAC

### Security Configuration

- Azure RBAC authorization enabled.
- Soft delete enabled with a 7-day retention period.
- Purge protection disabled for this low-cost lab environment.
- Access granted to the application managed identity through the Key Vault Secrets User role.

## 5. Managed Identity Authentication Test

To verify the managed identity configuration, an Azure Container Instance (ACI) was temporarily deployed as a test workload.

The container was assigned the `id-villestar-app` user-assigned managed identity.

### Test Procedure

1. Deploy an Azure Container Instance with the managed identity attached.
2. Open an interactive shell inside the running container.
3. Authenticate to Azure using the managed identity.
4. Use the Azure CLI to request a secret from Azure Key Vault.
5. Verify that the identity can retrieve the secret using its assigned RBAC permissions.

### Authentication

The Azure CLI was used to authenticate without supplying a username or password:

```bash
az login --identity --client-id <managed-identity-client-id>
```

## 6. Terraform Implementation

Terraform was used to provision and manage the identity and access management infrastructure.

The configuration was organized into separate files to keep resources modular and easier to maintain.

### Terraform Configuration Files

| File | Purpose |
|---|---|
| `providers.tf` | Defines Terraform providers and the remote state backend |
| `phase2-iam.tf` | Creates Entra ID security groups and Azure RBAC assignments |
| `managed-identity.tf` | Creates the user-assigned managed identity |
| `keyvault.tf` | Deploys Azure Key Vault and configures identity permissions |
| `main.tf` | Contains shared configuration and data sources |

### Deployment Workflow

The following Terraform commands were used to validate and deploy the infrastructure.

**Initialize Terraform:**

```bash
terraform init
```

## 7. Security Considerations and Best Practices

The Villestar environment incorporates several security practices designed to reduce unnecessary access and protect sensitive information.

### Least Privilege Access

Azure RBAC roles are assigned according to job responsibilities.

- Network administrators receive Network Contributor permissions.
- Security auditors receive Reader permissions.
- The application managed identity receives Key Vault Secrets User permissions.

### Passwordless Authentication

The application workload uses a managed identity instead of stored credentials.

This reduces the risk of exposing passwords or application secrets in source code and configuration files.

### Secret Management

Azure Key Vault provides centralized secret storage.

Secrets are retrieved by authorized workloads at runtime rather than being embedded in application code.

### Infrastructure as Code Security

The Terraform project follows these practices:

- Terraform state is stored remotely in Azure Storage.
- Terraform state files are excluded from Git.
- Credentials and sensitive variables must not be committed.
- The `.terraform` working directory is excluded from Git.
- The Terraform dependency lock file is retained in source control.

## 8. Project Summary

Phase 2 successfully implemented identity and access management within the Villestar Azure infrastructure.

The completed implementation includes:

- Microsoft Entra ID security groups for administrative access.
- Azure RBAC assignments using resource group and Key Vault scopes.
- A user-assigned managed identity for application authentication.
- Azure Key Vault for centralized secret management.
- Passwordless authentication testing using Azure Container Instances.
- Terraform-based infrastructure deployment and remote state management.

### Skills Demonstrated

- Microsoft Azure
- Microsoft Entra ID
- Azure Role-Based Access Control (RBAC)
- Managed Identities
- Azure Key Vault
- Azure Container Instances
- Terraform
- Infrastructure as Code (IaC)
- Cloud Security
- Git and GitHub

---

**Project:** Villestar Infrastructure  
**Phase:** 2 — Identity and Access Management  
**Status:** Completed  
**Deployment Method:** Terraform