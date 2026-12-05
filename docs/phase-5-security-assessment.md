# Phase 5 — Security Assessment and Hardening

## 1. Overview

Phase 5 focuses on strengthening the security posture of the Villestar Azure infrastructure through network security controls, identity protection, resource deletion safeguards, and Azure Policy.

The objective is to implement security controls using Terraform while documenting their purpose, scope, and remaining limitations.

**Environment:** Azure  
**Infrastructure as Code:** Terraform  
**Resource Group:** `rg-villestar-lab`  
**Region:** East US 2

## 2. Network Security Hardening

### Network Security Groups

The infrastructure uses four Network Security Groups:

- Web
- Application
- Database
- Management

The following inbound traffic restrictions are configured:

| Tier | Permitted inbound traffic |
|---|---|
| Web | HTTP (80) and HTTPS (443) from Internet |
| Application | TCP 8080 from Web subnet |
| Database | TCP 1433 from Application subnet |
| Management | No custom inbound allow rules |

Additional controls:

- Management access to the Web, Application, and Database tiers is restricted to the Management subnet.
- Inbound traffic from the VirtualNetwork service tag is explicitly denied on the Web, Application, Database, and Management NSGs, subject to higher-priority allow rules.
- The Management subnet is intentionally empty in the current lab environment.

### Remaining Network Security Considerations

- Outbound traffic currently uses Azure's default NSG outbound rules.
- No workload connectivity testing has been performed because the lab does not contain deployed virtual machines.
- Future management infrastructure will require explicitly designed administrative access rules.

## 3. Identity and Access Management

### Managed Identity

A user-assigned managed identity is configured:

`id-villestar-app`

The identity is intended for application-level access to Azure resources without embedding credentials in application code.

Terraform lifecycle protection is configured using:

`prevent_destroy = true`

This helps prevent accidental identity deletion or replacement.

### Key Vault Permissions

The application identity receives the following role:

| Setting | Configuration |
|---|---|
| Identity | `id-villestar-app` |
| Role | Key Vault Secrets User |
| Scope | Villestar Key Vault |
| Assignment type | Azure RBAC |

The Secrets User role provides access to secret contents without granting broader Key Vault administrative permissions.

### Entra ID Groups

Two security groups are configured:

- `SG-Villestar-Network-Admins`
- `SG-Villestar-Security-Auditors`

Role assignments:

| Group | Role | Scope |
|---|---|---|
| Network Admins | Network Contributor | Resource Group |
| Security Auditors | Reader | Resource Group |

The Security Auditors group has configured membership. Network Admins membership remains unconfigured.

## 4. Resource Protection

Azure management locks are being used to protect critical infrastructure from accidental deletion.

The configured lock level is:

`CanNotDelete`

The following locks are defined in Terraform:

| Resource | Lock |
|---|---|
| Villestar resource group | CanNotDelete |
| Terraform state storage account | CanNotDelete |
| Key Vault | CanNotDelete |
| Log Analytics workspace | CanNotDelete |

The resource group lock has already been deployed. The remaining resource-specific locks are defined in Terraform and await the final Phase 5 deployment.

### Managed Identity Protection

The application managed identity also uses Terraform's `prevent_destroy` lifecycle setting.

This provides an additional safeguard against accidental deletion or replacement.

## 5. Azure Policy Security Baseline

Three built-in Azure Policy assignments are defined at the Villestar resource group scope.

| Policy | Purpose | Effect |
|---|---|---|
| Secure transfer for storage accounts | Audit storage accounts that do not require HTTPS | Audit |
| Storage accounts should disable public network access | Identify storage accounts permitting public network access | Audit |
| Key Vault should disable public network access | Identify Key Vaults permitting public network access | Audit |

These assignments are designed to provide visibility into potentially insecure configurations without automatically modifying existing infrastructure.

The policies are defined in `terraform/policy.tf` and await final deployment.

## 6. Key Vault Security

The Villestar Key Vault uses:

- Azure RBAC authorization.
- Standard SKU.
- Seven-day soft-delete retention.
- Purge protection.
- Managed identity-based access.

### Outstanding Security Considerations

Public network access is currently enabled.

Network ACL restrictions have not been configured.

Private Endpoint integration remains a potential future improvement, subject to infrastructure cost and operational requirements.

The current configuration prioritizes maintaining administrative and Terraform access while documenting the exposure.

## 7. Monitoring and Auditing

Monitoring infrastructure includes:

- Log Analytics workspace: `law-villestar-prod`
- Thirty-day workspace retention.
- Key Vault diagnostic settings.
- Storage account diagnostic settings.
- Key Vault audit event collection.

These controls provide a foundation for investigating access activity and infrastructure events.

Additional alert delivery and monitoring validation remain separate operational tasks.

## 8. Security Limitations and Future Improvements

The following items remain outstanding:

| Area | Outstanding improvement |
|---|---|
| Network security | Restrict outbound traffic where workload requirements are established |
| Management access | Design and test a secure administrative access path |
| Key Vault | Evaluate network restrictions and Private Endpoint integration |
| Managed identity | Demonstrate actual application authentication |
| Azure Policy | Deploy assignments and review compliance results |
| Monitoring | Validate alert delivery and diagnostic ingestion |
| Network testing | Perform connectivity and segmentation tests when workloads exist |
| Security validation | Review effective permissions and resource access |

These limitations are documented rather than represented as completed security controls.

## 9. Validation and Deployment Status

Phase 5 uses a batch deployment workflow.

The remaining Terraform configuration will be reviewed together before the final deployment.

- [x] Management NSG inbound restriction deployed.
- [x] Resource group deletion lock deployed.
- [x] Managed identity lifecycle protection configured.
- [x] Key Vault role assignment reviewed.
- [x] Key Vault security configuration reviewed.
- [x] Storage HTTPS audit policy defined.
- [x] Storage public access audit policy defined.
- [x] Key Vault public access audit policy defined.
- [ ] Terraform state storage account lock deployed.
- [ ] Key Vault deletion lock deployed.
- [ ] Log Analytics deletion lock deployed.
- [ ] Azure Policy assignments deployed.
- [ ] Final Terraform validation.
- [ ] Final Terraform plan review.
- [ ] Final Terraform apply.
- [ ] Post-deployment security validation.

## 10. Conclusion

Phase 5 establishes additional security safeguards across the Villestar Azure environment.

The implementation focuses on network segmentation, least-privilege identity permissions, resource protection, and policy-based security auditing.

Terraform provides a consistent and repeatable method for defining these controls.

The remaining work is to validate the complete configuration, deploy the pending changes, and verify their effective behavior in Azure.
