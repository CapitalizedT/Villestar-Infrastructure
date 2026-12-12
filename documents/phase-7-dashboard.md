# Phase 7 — Live Infrastructure Dashboard

**Project:** Villestar Infrastructure  
**Phase:** 7 — Live Infrastructure Dashboard  
**Status:** Implemented and Deployed  
**Platform:** Microsoft Azure  
**Deployment:** GitHub Actions  

---

## 1. Overview

Phase 7 introduces a live infrastructure dashboard for the Villestar Azure environment.

The dashboard provides a centralized, read-only view of infrastructure resources, networking components, and monitoring services.

Rather than relying exclusively on manually maintained JSON files, the dashboard retrieves current Azure infrastructure information through a dedicated serverless API backend.

The implementation uses a decoupled frontend and backend architecture:

- Azure Static Web Apps hosts the frontend.
- Azure Functions provides the Python API backend.
- Microsoft Entra ID managed identity authenticates the backend to Azure.
- Azure Resource Manager SDKs retrieve infrastructure information.
- GitHub Actions automates frontend deployment.

The dashboard is designed to expose aggregate infrastructure information publicly without disclosing detailed resource configurations or security rules.

## 2. Architecture

### Frontend

**Service:** Azure Static Web Apps  
**Application:** `villestar-dashboard`  
**Hosting Tier:** Free

Frontend technologies:

- HTML
- CSS
- JavaScript

Responsibilities:

- Display infrastructure metrics.
- Retrieve data from the Azure Functions API.
- Display networking and monitoring summaries.
- Provide manual data refresh functionality.
- Handle API connectivity and loading errors.

### Backend

**Service:** Azure Functions  
**Application:** `villestar-api`  
**Runtime:** Python 3.11  
**Hosting Plan:** Flex Consumption

The backend retrieves infrastructure information using Azure management SDKs.

Responsibilities:

- Authenticate to Azure using managed identity.
- Retrieve resource inventory.
- Retrieve networking information.
- Retrieve monitoring configuration counts.
- Calculate aggregate infrastructure statistics.
- Return JSON responses to the frontend.

### Identity and Access Management

The Function App uses a system-assigned managed identity.

The identity has the Azure Reader role at the following scope:

`rg-villestar-lab`

This provides read-only access to the resource group without requiring subscription-wide Reader permissions.

No Azure credentials are embedded in the frontend JavaScript.

## 3. Architecture and Data Flow

The dashboard follows this request and response sequence:

1. A user accesses the dashboard through Azure Static Web Apps.
2. The frontend JavaScript sends an HTTPS request to the public summary API.
3. Azure Functions receives the request.
4. The Function App authenticates to Azure using its system-assigned managed identity.
5. Azure management SDKs retrieve authorized infrastructure information.
6. The backend calculates aggregate resource and monitoring statistics.
7. The API returns a sanitized JSON response.
8. The frontend updates the dashboard.

### Data Flow Diagram

```text
                  User
                   |
                   v
       Azure Static Web Apps
          Dashboard Frontend
                   |
                   | HTTPS Request
                   v
          Azure Functions API
             villestar-api
                   |
                   | Managed Identity
                   v
             Microsoft Entra ID
                   |
                   | Azure RBAC
                   v
          Azure Resource Manager
                   |
          +--------+---------+
          |        |         |
          v        v         v
       Compute  Networking Monitoring
          |        |         |
          +--------+---------+
                   |
                   v
          Aggregate JSON Data
                   |
                   v
          Dashboard Frontend
```

## 4. API Implementation

The backend provides separate endpoints for public summary information and protected detailed inventory.

### Public Summary Endpoint

`GET /api/public-summary`

Authentication: Anonymous

Purpose:

Returns sanitized aggregate information for the public dashboard.

Example response:

```json
{
  "dataType": "live-azure-public",
  "summary": {
    "totalResources": 23,
    "resourceGroups": 1,
    "resourceCategories": {
      "networking": 10,
      "security": 2,
      "monitoring": 5,
      "storage": 1,
      "other": 5
    }
  },
  "networking": {
    "virtualNetworkCount": 1,
    "subnetCount": 4,
    "networkSecurityGroupCount": 4
  },
  "monitoring": {
    "status": "available",
    "workspaceCount": 1,
    "metricAlertCount": 1,
    "activityLogAlertCount": 1,
    "actionGroupCount": 2
  }
}
```

*Example validation response. Resource counts may change as infrastructure is updated.*

The endpoint intentionally excludes detailed resource names, IP address ranges, security rules, and alert configurations.

### Protected Resource Endpoint

`GET /api/resources`

Authentication: Azure Functions host key

Purpose:

Provides detailed infrastructure inventory for authorized administrative access.

This endpoint is separate from the public dashboard summary.

Function keys must not be embedded in public frontend JavaScript or committed to source control.

## 5. Azure Services and SDKs

The backend uses the following Azure SDK packages:

| Package | Purpose |
|---|---|
| `azure-functions` | Azure Functions runtime integration |
| `azure-identity` | Managed identity authentication |
| `azure-mgmt-resource` | Azure resource inventory |
| `azure-mgmt-network` | Networking resource information |
| `azure-mgmt-monitor` | Monitoring and alert information |

The backend retrieves resource information using resource-group-scoped operations.

Examples include:

- Resource inventory through `list_by_resource_group`.
- Metric alerts through `metric_alerts.list_by_resource_group`.
- Activity Log alerts through `activity_log_alerts.list_by_resource_group`.
- Action groups through `action_groups.list_by_resource_group`.

This keeps API access aligned with the Function App's resource-group-level Reader assignment.

## 6. Security Configuration

Security was an important design consideration during implementation.

### Managed Identity

The Function App uses a system-assigned managed identity instead of storing Azure service principal credentials in application code.

### Least Privilege

The Reader role is assigned at the `rg-villestar-lab` resource group scope.

The backend does not require subscription-wide Reader permissions for its current functionality.

### API Separation

The public summary endpoint returns aggregate information only.

Detailed resource inventory remains protected by a Function key.

### CORS

Cross-Origin Resource Sharing is configured to allow requests from:

Production:

`https://proud-ground-0e0c87d0f.6.azurestaticapps.net`

Local development:

`http://localhost:8000`

Only the required frontend origins should be allowed.

### Frontend Security

- No Azure credentials are stored in frontend JavaScript.
- No Function keys are exposed through public API requests.
- API communication uses HTTPS.
- Public responses are restricted to sanitized aggregate information.

## 7. GitHub Actions Deployment

The frontend is deployed through GitHub Actions.

**Workflow:** `.github/workflows/deploy-dashboard.yml`

### Deployment Trigger

The workflow runs when changes are pushed to the `main` branch that affect:

- `dashboard/**`
- `.github/workflows/deploy-dashboard.yml`

Manual execution is also supported through `workflow_dispatch`.

### Deployment Process

1. GitHub Actions checks out the repository.
2. Dashboard frontend files are copied into a deployment directory.
3. The separate Python API source directory is excluded.
4. The Azure Static Web Apps deployment action publishes the frontend.
5. Azure serves the updated dashboard.

### Deployment Authentication

The deployment token is stored as a GitHub repository Actions secret:

`AZURE_STATIC_WEB_APPS_API_TOKEN`

The credential is referenced by the workflow rather than stored directly in source code.

### Deployment Separation

The frontend and backend are deployed independently.

- Frontend: GitHub Actions and Azure Static Web Apps.
- Backend: Azure Functions deployment tooling.

The dashboard workflow does not execute Terraform plans or apply infrastructure changes.

## 8. Local Development and Testing

The frontend can be tested locally using Python's built-in HTTP server.

From the repository root:

```bash
cd dashboard
python3 -m http.server 8000
```

Open:

`http://localhost:8000`

The frontend requests data from the deployed Azure Functions API.

Local testing requires the development origin to be included in the Function App's CORS configuration.

### Validation Tests

The following tests were completed:

| Test | Expected Result | Status |
|---|---|---|
| Azure Function endpoint availability | API returns JSON | Passed |
| Public summary endpoint | Sanitized aggregate response | Passed |
| Managed identity authentication | Backend retrieves Azure data | Passed |
| Resource inventory | Counts match Azure environment | Passed |
| Networking summary | Counts match Azure environment | Passed |
| Monitoring summary | Counts match Azure environment | Passed |
| Local frontend integration | Dashboard retrieves live data | Passed |
| CORS configuration | Local frontend origin permitted | Passed |
| GitHub Actions deployment | Workflow completes successfully | Passed |
| Production dashboard | Live data displayed correctly | Passed |

## 9. Cost Considerations

The dashboard uses Azure Static Web Apps Free tier for frontend hosting.

The backend uses Azure Functions Flex Consumption.

Cost considerations include:

- Function execution and resource consumption.
- Storage associated with serverless hosting.
- Azure monitoring and logging.
- Any additional infrastructure used by the lab.

The dashboard frontend remains on the Free tier.

Azure Functions consumption costs should be monitored against the project's target budget of under $20 per month.

## 10. Repository Components

```text
dashboard/
├── api/
│   ├── function_app.py
│   ├── host.json
│   └── requirements.txt
│
├── assets/
│   └── logo.svg
│
├── data/
│   └── infrastructure.json
│
├── favicon.svg
├── index.html
├── README.md
├── script.js
└── style.css

.github/
└── workflows/
    └── deploy-dashboard.yml
```

## 11. Implementation Results

Phase 7 successfully introduced a live operational dashboard into the Villestar Infrastructure environment.

The implementation demonstrates:

- Azure Static Web Apps deployment.
- Azure Functions serverless development.
- Python-based Azure API integration.
- Managed identity authentication.
- Resource-group-scoped Azure RBAC.
- Secure separation of public and protected API endpoints.
- Frontend-to-backend API integration.
- CORS configuration.
- GitHub Actions continuous deployment.
- Infrastructure visibility through live aggregate metrics.

The dashboard was deployed to production and verified against the Azure environment.

## 12. Future Improvements

Potential enhancements include:

- Additional infrastructure health indicators.
- Historical resource count tracking.
- More detailed monitoring visualizations.
- Azure service availability indicators.
- Additional operational metrics.
- Improved API error reporting.
- Automated backend deployment through GitHub Actions.
- Expanded dashboard documentation and architecture diagrams.

---

**Phase 7 Status: Implemented, Deployed, and Validated**

The Villestar Infrastructure project now includes a live Azure infrastructure dashboard backed by a separately deployed serverless API.