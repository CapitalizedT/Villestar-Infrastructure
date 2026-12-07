# Identity and Access Management Validation

## 1. Overview

Villestar Infrastructure uses Microsoft Entra ID
security groups and Azure RBAC to manage access.

## 2. Security Groups

| Group | Azure Role | Scope |
|---|---|---|
| SG-Villestar-Network-Admins | Network Contributor | rg-villestar-lab |
| SG-Villestar-Security-Auditors | Reader | rg-villestar-lab |

## 3. Group Membership

- Signed-in user added to Security Auditors.
- Network Admins membership not configured.

## 4. Managed Identity

Identity: id-villestar-app

Type: User-assigned managed identity.

Key Vault access: Key Vault Secrets User.

## 5. Key Vault Security

- RBAC authorization enabled.
- Standard SKU.
- Soft delete retention: 7 days.
- Purge protection enabled.
- Terraform-managed configuration.

## 6. Validation

- [x] Entra ID security groups created.
- [x] Network Contributor assignment verified.
- [x] Reader assignment verified.
- [x] Security Auditors membership verified.
- [x] Key Vault purge protection enabled.
- [x] Terraform validation successful.

## 7. Outstanding Improvements

- Configure Terraform-managed group membership.
- Validate effective user permissions.
- Review Key Vault network restrictions.
- Demonstrate managed identity authentication.
- Restrict Key Vault public network access.
- Evaluate Private Endpoint integration for production deployments.
- Implement network access restrictions and validate administrative connectivity.