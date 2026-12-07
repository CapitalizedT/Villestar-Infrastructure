# Phase 3 — Monitoring and Observability

## 1. Log Analytics Workspace

### Overview

Deployed an Azure Log Analytics Workspace to centralize infrastructure monitoring data and provide a platform for log collection, querying, and analysis.

### Configuration

| Setting | Value |
|---|---|
| Workspace Name | `law-villestar-prod` |
| SKU | `PerGB2018` |
| Retention | 30 days |
| Environment | Lab |
| Deployment Method | Terraform |

### Purpose

The workspace provides centralized visibility into Azure infrastructure activity and supports operational monitoring and security investigations.

Administrators can use the workspace to:

- Collect diagnostic logs from Azure resources.
- Investigate security-related events.
- Monitor infrastructure activity.
- Analyze operational data using Kusto Query Language (KQL).

---

## 2. Key Vault Diagnostic Settings

### Overview

Configured Azure Monitor diagnostic settings to forward Key Vault audit logs to the Log Analytics Workspace.

### Configuration

| Setting | Value |
|---|---|
| Key Vault | `kv-villestar-lab-unique` |
| Diagnostic Setting | `diag-keyvault-villestar` |
| Log Category | `AuditEvent` |
| Destination | `law-villestar-prod` |

### Purpose

Key Vault diagnostic logging provides visibility into operations performed against the vault, supporting security monitoring, access investigations, and troubleshooting.

### Validation

Confirmed that Key Vault audit events were ingested into Log Analytics.

Used Kusto Query Language (KQL) to inspect audit activity and investigate authorization failures.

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

This demonstrated how centralized diagnostic logging and KQL queries can help administrators investigate access issues and troubleshoot permission-related problems.

---

## 3. Storage Account Diagnostic Settings

### Overview

Configured Azure Monitor diagnostic settings to collect Blob Storage activity and forward diagnostic data to the Log Analytics Workspace.

### Configuration

| Setting | Value |
|---|---|
| Storage Account | Terraform state storage account |
| Diagnostic Setting | `diag-storage-villestar` |
| Resource Scope | Blob Service |
| Log Categories | `StorageRead`, `StorageWrite`, `StorageDelete` |
| Metric Category | `Transaction` |
| Destination | `law-villestar-prod` |

### Purpose

Storage diagnostics provide visibility into operations performed against the Blob Storage service.

Collected telemetry supports:

- Monitoring storage read and write operations.
- Investigating storage deletion activity.
- Reviewing transaction metrics.
- Troubleshooting storage access and operational issues.

### Validation

Confirmed that the storage diagnostic setting was deployed through Terraform and recorded in Terraform state.

The configuration forwards selected Blob Storage logs and transaction metrics to the Log Analytics Workspace.

---

## 4. Azure Monitor Action Group

### Overview

Created an Azure Monitor Action Group to centralize notification handling for infrastructure monitoring alerts.

The Action Group is configured to support email notifications when associated Azure Monitor alert rules are triggered.

### Purpose

Action Groups define notification recipients and response actions for Azure Monitor alerts.

They provide a centralized mechanism for delivering notifications about infrastructure events and potential operational or security issues.

### Configuration

| Setting | Value |
|---|---|
| Resource Type | Azure Monitor Action Group |
| Notification Method | Email |
| Deployment Method | Terraform |
| Intended Use | Infrastructure alert notifications |

### Validation

The Action Group is part of the monitoring and observability configuration.

Alert rule integration and end-to-end email notification delivery should be validated separately.

---

## 5. Monitoring and Observability Summary

The Villestar Infrastructure monitoring configuration establishes centralized logging and notification capabilities using Azure Monitor and Log Analytics.

Implemented capabilities include:

- Centralized log collection through Log Analytics.
- Key Vault audit logging.
- Blob Storage diagnostic logging and transaction metrics.
- KQL-based investigation of infrastructure activity.
- Azure Monitor Action Group for email notification handling.
- Terraform-managed monitoring configuration.

### Future Improvements

- Configure additional infrastructure alert rules.
- Validate end-to-end email notification delivery.
- Develop additional KQL queries for security investigations.
- Establish monitoring coverage for future infrastructure workloads.
- Review Log Analytics ingestion and retention costs.
