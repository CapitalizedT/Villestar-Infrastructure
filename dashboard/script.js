
const API_URL = "http://localhost:7071/api/resources";

// Find the dashboard elements that JavaScript needs to update.
const resourceTable = document.getElementById("resourceTable");
const refreshButton = document.getElementById("refreshButton");
const resourceCount = document.getElementById("resourceCount");
const resourceGroupCount = document.getElementById("resourceGroupCount");
const networkComponentCount = document.getElementById("networkComponentCount");
const apiStatus = document.getElementById("apiStatus");

// Load live infrastructure data from Azure.
async function loadInfrastructureData() {
  try {
    resourceTable.innerHTML = `
      <tr><td colspan="5">Loading Azure resources...</td></tr>
    `;

    apiStatus.textContent = "Connecting";

    const response = await fetch(API_URL);

    if (!response.ok) {
      throw new Error(`API request failed: ${response.status}`);
    }

    const data = await response.json();

    // Update the dashboard summary cards.
    resourceCount.textContent = data.summary.totalResources;
    resourceGroupCount.textContent = data.summary.resourceGroups;

    // Count resources belonging to Azure Networking.
    const networkCount = data.resources.filter((resource) =>
      resource.type.startsWith("Microsoft.Network")
    ).length;

    networkComponentCount.textContent = networkCount;

    // Display the API connection status.
    apiStatus.textContent = "Connected";

    // Render the live Azure information.
    renderResources(data.resources);
    updateNetworkingOverview(data.networking);
    renderNsgRules(data.networking);
    renderMonitoring(data.monitoring);

  } catch (error) {
    console.error("Azure API error:", error);

    apiStatus.textContent = "Offline";

    resourceTable.innerHTML = `
      <tr>
        <td colspan="5">
          Unable to retrieve live Azure data.
          Check that Azure Functions is running.
        </td>
      </tr>
    `;

    showMonitoringError();
  }
}

// Display Azure resources in the dashboard table.
function renderResources(resources) {
  resourceTable.innerHTML = "";

  resources.forEach((resource) => {
    const row = document.createElement("tr");
    const area = getResourceArea(resource.type);

    row.innerHTML = `
      <td>${escapeHTML(resource.name)}</td>
      <td>${escapeHTML(resource.type)}</td>
      <td>${escapeHTML(resource.resourceGroup || "Unknown")}</td>
      <td>${escapeHTML(resource.location || "Global")}</td>
      <td>${escapeHTML(area)}</td>
    `;

    resourceTable.appendChild(row);
  });
}

// Categorize resources based on their Azure resource type.
function getResourceArea(type) {
  if (type.startsWith("Microsoft.Network")) return "Networking";

  if (
    type.startsWith("Microsoft.KeyVault") ||
    type.startsWith("Microsoft.ManagedIdentity")
  ) return "Security";

  if (
    type.startsWith("Microsoft.Insights") ||
    type.startsWith("Microsoft.OperationalInsights")
  ) return "Monitoring";

  if (type.startsWith("Microsoft.Storage")) return "Storage";

  return "Other";
}

// Display the virtual network and its subnet information.
function updateNetworkingOverview(networking) {
  const container = document.getElementById("networkResources");

  if (!networking) {
    container.innerHTML = "<p>No virtual network information available.</p>";
    return;
  }

  const subnets = networking.subnets || [];
  const prefixes = networking.addressPrefixes || [];

  container.innerHTML = `
    <div class="network-summary">
      <h3>${escapeHTML(networking.name || "Virtual network")}</h3>
      <p>Location: ${escapeHTML(networking.location || "Unknown")}</p>
      <p>Address space: ${escapeHTML(prefixes.join(", ") || "Not available")}</p>
    </div>

    <div class="table-container">
      <table>
        <thead>
          <tr>
            <th>SUBNET</th>
            <th>ADDRESS PREFIX</th>
            <th>NETWORK SECURITY GROUP</th>
          </tr>
        </thead>
        <tbody>
          ${subnets.map((subnet) => `
            <tr>
              <td>${escapeHTML(subnet.name)}</td>
              <td>${escapeHTML(subnet.addressPrefix || "Not available")}</td>
              <td>${escapeHTML(subnet.networkSecurityGroup || "None")}</td>
            </tr>
          `).join("")}
        </tbody>
      </table>
    </div>
  `;
}

// Display custom NSG rules returned by Azure.
function renderNsgRules(networking) {
  const nsgCount = document.getElementById("nsgCount");
  const nsgRulesTable = document.getElementById("nsgRulesTable");

  const groups = networking?.networkSecurityGroups || [];

  nsgCount.textContent = groups.length;

  const rows = groups.flatMap((nsg) =>
    (nsg.securityRules || []).map((rule) => `
      <tr>
        <td>${escapeHTML(nsg.name)}</td>
        <td>${escapeHTML(rule.name)}</td>
        <td>${escapeHTML(rule.priority ?? "—")}</td>
        <td>${escapeHTML(rule.direction || "—")}</td>
        <td>${escapeHTML(rule.access || "—")}</td>
        <td>${escapeHTML(rule.protocol || "—")}</td>
        <td>${escapeHTML(rule.source || "*")}</td>
        <td>${escapeHTML(rule.destination || "*")}</td>
        <td>${escapeHTML(rule.destinationPort || "*")}</td>
      </tr>
    `)
  );

  nsgRulesTable.innerHTML = rows.length
    ? rows.join("")
    : `<tr><td colspan="9">No custom NSG rules found.</td></tr>`;
}

// Display Azure monitoring configuration.
function renderMonitoring(monitoring) {
  const status = document.getElementById("monitoringStatus");

  if (!monitoring || monitoring.status !== "available") {
    status.textContent = "Unavailable";
    status.className = "review";
    showMonitoringError();
    return;
  }

  const workspaces = monitoring.workspaces || [];
  const metricAlerts = monitoring.metricAlerts || [];
  const activityAlerts = monitoring.activityLogAlerts || [];
  const actionGroups = monitoring.actionGroups || [];

  // Update monitoring summary cards.
  document.getElementById("workspaceCount").textContent = workspaces.length;
  document.getElementById("metricAlertCount").textContent = metricAlerts.length;
  document.getElementById("activityAlertCount").textContent = activityAlerts.length;
  document.getElementById("actionGroupCount").textContent = actionGroups.length;

  status.textContent = "Available";
  status.className = "configured";

  // Render Log Analytics workspaces.
  document.getElementById("workspaceTable").innerHTML =
    workspaces.length
      ? workspaces.map((workspace) => `
          <tr>
            <td>${escapeHTML(workspace.name)}</td>
            <td>${escapeHTML(workspace.resourceGroup || "Unknown")}</td>
            <td>${escapeHTML(workspace.location || "Unknown")}</td>
            <td>${escapeHTML(workspace.type || "Unknown")}</td>
          </tr>
        `).join("")
      : `<tr><td colspan="4">No workspaces found.</td></tr>`;

  // Render metric alerts.
  document.getElementById("metricAlertsTable").innerHTML =
    metricAlerts.length
      ? metricAlerts.map((alert) => `
          <tr>
            <td>${escapeHTML(alert.name)}</td>
            <td>${escapeHTML(alert.description || "No description")}</td>
            <td>${escapeHTML(getSeverityLabel(alert.severity))}</td>
            <td>${escapeHTML(alert.enabled ? "Enabled" : "Disabled")}</td>
            <td>${escapeHTML(alert.actionGroupCount ?? 0)}</td>
          </tr>
        `).join("")
      : `<tr><td colspan="5">No metric alerts found.</td></tr>`;

  // Render Activity Log alerts.
  document.getElementById("activityAlertsTable").innerHTML =
    activityAlerts.length
      ? activityAlerts.map((alert) => `
          <tr>
            <td>${escapeHTML(alert.name)}</td>
            <td>${escapeHTML(alert.description || "No description")}</td>
            <td>${escapeHTML(alert.enabled ? "Enabled" : "Disabled")}</td>
            <td>${escapeHTML((alert.conditions || []).map((condition) =>
              `${condition.field}: ${condition.equals || "Any value"}`
            ).join("; ") || "No conditions")}</td>
            <td>${escapeHTML(alert.actionGroupCount ?? 0)}</td>
          </tr>
        `).join("")
      : `<tr><td colspan="5">No Activity Log alerts found.</td></tr>`;

  // Render action groups without exposing receiver destinations.
  document.getElementById("actionGroupsTable").innerHTML =
    actionGroups.length
      ? actionGroups.map((group) => `
          <tr>
            <td>${escapeHTML(group.name)}</td>
            <td>${escapeHTML(group.resourceGroup || "Unknown")}</td>
            <td>${escapeHTML(group.shortName || "—")}</td>
            <td>${escapeHTML(group.enabled ? "Enabled" : "Disabled")}</td>
            <td>${escapeHTML(group.receiverCount ?? 0)}</td>
          </tr>
        `).join("")
      : `<tr><td colspan="5">No action groups found.</td></tr>`;
}

// Convert Azure alert severity numbers into readable labels.
function getSeverityLabel(severity) {
  const labels = {
    0: "0 - Critical",
    1: "1 - Error",
    2: "2 - Warning",
    3: "3 - Informational",
    4: "4 - Verbose"
  };

  return labels[severity] || "Unknown";
}

// Display a monitoring error without hiding the rest of the dashboard.
function showMonitoringError() {
  document.getElementById("monitoringStatus").textContent = "Unavailable";
  document.getElementById("monitoringStatus").className = "review";

  const tables = [
    ["workspaceTable", 4],
    ["metricAlertsTable", 5],
    ["activityAlertsTable", 5],
    ["actionGroupsTable", 5]
  ];

  tables.forEach(([id, columns]) => {
    document.getElementById(id).innerHTML =
      `<tr><td colspan="${columns}">Monitoring data unavailable.</td></tr>`;
  });
}

// Protect the dashboard when inserting text into HTML.
function escapeHTML(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#039;"
  })[character]);
}

// Refresh the dashboard when the refresh button is clicked.
refreshButton.addEventListener("click", loadInfrastructureData);

// Retrieve live data when the dashboard opens.
loadInfrastructureData();
