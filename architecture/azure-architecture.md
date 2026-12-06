
# Villestar Infrastructure — Azure Architecture

## Architecture Overview

The following diagram illustrates the Azure infrastructure deployed and configured through Terraform.

```mermaid
flowchart TB
    Internet((Internet))

    subgraph Azure["Microsoft Azure"]
        subgraph RG["Resource Group: rg-villestar-lab"]

            subgraph Network["Network Infrastructure"]
                VNET["Virtual Network<br/>vnet-villestar-prod<br/>10.10.0.0/16"]

                WEB["Web Subnet<br/>10.10.1.0/24"]
                APP["Application Subnet<br/>10.10.2.0/24"]
                DB["Database Subnet<br/>10.10.3.0/24"]
                MGMT["Management Subnet<br/>10.10.4.0/24"]

                VNET --> WEB
                VNET --> APP
                VNET --> DB
                VNET --> MGMT

                NSG["Network Security Groups<br/>Web | Application | Database | Management"]
                RT["Route Tables<br/>Web | Application | Database"]
                DNS["Private DNS Zone<br/>villestar.internal"]

                WEB -.-> NSG
                APP -.-> NSG
                DB -.-> NSG
                MGMT -.-> NSG

                WEB -.-> RT
                APP -.-> RT
                DB -.-> RT

                DNS --- VNET
            end

            subgraph Identity["Identity and Access Management"]
                ENTRA["Microsoft Entra ID"]
                NETADMIN["SG-Villestar-Network-Admins"]
                AUDIT["SG-Villestar-Security-Auditors"]
                MI["User-Assigned Managed Identity"]

                ENTRA --> NETADMIN
                ENTRA --> AUDIT
                ENTRA --> MI
            end

            subgraph Security["Security Infrastructure"]
                KV["Azure Key Vault<br/>RBAC Enabled"]
                POLICY["Azure Policy Assignments<br/>Audit Controls"]
                LOCKS["Resource Locks<br/>Deletion Protection"]

                MI -->|"Key Vault Secrets User"| KV
            end

            subgraph Monitoring["Monitoring and Diagnostics"]
                LAW["Log Analytics Workspace"]
                DIAG["Diagnostic Settings"]
                ALERT["Activity Log Alerts"]

                DIAG --> LAW
            end

            ENTRA -->|"RBAC Assignments"| RG
            POLICY --> RG
            LOCKS --> RG
        end
    end

    Internet -.->|"Network access rules"| WEB

    WORKLOAD["Application Workloads<br/>Not Yet Deployed"]

    WORKLOAD -.->|"Future implementation"| WEB
```

## Architecture Notes

- The Azure Virtual Network uses the `10.10.0.0/16` address space.
- Four subnets provide logical network segmentation.
- Network Security Groups implement inbound traffic controls.
- Three route tables are configured for the web, application, and database tiers.
- Private DNS provides internal name resolution.
- Microsoft Entra ID provides identity and access management.
- The user-assigned managed identity has the Key Vault Secrets User role.
- Azure Policy assignments provide audit-oriented security controls.
- Resource locks help protect infrastructure against accidental deletion.
- Diagnostic settings and Log Analytics provide monitoring capabilities.
- Application workloads have not yet been deployed.
