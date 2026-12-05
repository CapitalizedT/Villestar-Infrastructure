# Phase 3: Monitoring and Observability

## 1. Log Analytics Workspace

### Overview

Deployed an Azure Log Analytics Workspace to centralize monitoring data and provide a location for querying infrastructure logs.

### Configuration

| Setting | Value |
|---|---|
| Workspace Name | law-villestar-prod |
| SKU | PerGB2018 |
| Retention | 30 days |
| Environment | Lab |
| Deployment Method | Terraform |

### Purpose

The workspace provides centralized log collection and analysis for Azure resources.

It allows administrators to:

- Collect diagnostic logs.
- Investigate security events.
- Monitor infrastructure activity.
- Query logs using Kusto Query Language (KQL).

---

## 2. Key Vault Diagnostic Settings

### Overview

Configured Azure Monitor diagnostic settings to send Key Vault audit logs to the Log Analytics workspace.

### Configuration

| Setting | Value |
|---|---|
| Key Vault | kv-villestar-lab-unique |
| Diagnostic Setting | diag-keyvault-villestar |
| Log Category | AuditEvent |
| Destination | law-villestar-prod |

### Validation

Confirmed that Key Vault audit events were successfully ingested into Log Analytics.

Used Kusto Query Language (KQL) to inspect and analyze audit activity.

### KQL Queries

**1. Retrieve Recent Audit Events**

```kusto
AzureDiagnostics
| where Category == "AuditEvent"
| sort by TimeGenerated desc
| take 10
```

**2. Count Audit Events by Hour**

```kusto
AzureDiagnostics
| where Category == "AuditEvent"
| summarize EventCount = count() by bin(TimeGenerated, 1h)
| order by TimeGenerated desc
```

**3. Investigate Denied Operations**

```kusto
AzureDiagnostics
| where Category == "AuditEvent"
| where ResultSignature == "Forbidden"
| project TimeGenerated, OperationName, ResultSignature, ResultDescription
| order by TimeGenerated desc
```

### Findings

Identified denied Key Vault certificate contact operations associated with authorization failures.

This demonstrated how Azure diagnostic logs can be used to investigate access issues and troubleshoot permissions.

---

## 3. Storage Account Diagnostic Settings

### Overview

Configured Azure Monitor diagnostic settings to collect storage account activity and send diagnostic data to the Log Analytics workspace.

### Configuration

| Setting | Value |
|---|---|
| Storage Account | Terraform state storage account |
| Diagnostic Setting | diag-storage-villestar |
| Resource Scope | Blob Service |
| Log Categories | StorageRead, StorageWrite, StorageDelete |
| Metric Category | Transaction |
| Destination | law-villestar-prod |

### Purpose

Storage diagnostics provide visibility into operations performed against the Blob Storage service.

The collected data can help administrators:

- Monitor storage read and write operations.
- Investigate storage deletion activity.
- Review transaction metrics.
- Troubleshoot access and storage-related issues.

### Validation

Confirmed that the storage diagnostic setting was successfully deployed through Terraform and exists in Terraform state.

The configuration sends selected Blob Storage logs and transaction metrics to the Log Analytics workspace.

---

## 4. Azure Monitor Action Group

### Overview

Created an Azure Monitor Action Group to handle alert notifications and deliver email notifications