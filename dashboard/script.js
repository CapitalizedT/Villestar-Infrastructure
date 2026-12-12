
// Public Azure Function endpoint.
// This endpoint returns sanitized infrastructure counts only.
const API_URL =
  "https://villestar-api-bhebfzcuhbh9cwc6.eastus2-01.azurewebsites.net/api/public-summary";

// Find the dashboard elements that JavaScript needs to update.
const resourceTable = document.getElementById("resourceTable");
const refreshButton = document.getElementById("refreshButton");
const resourceCount = document.getElementById("resourceCount");
const resourceGroupCount = document.getElementById("resourceGroupCount");
const networkComponentCount = document.getElementById("networkComponentCount");
const apiStatus = document.getElementById("apiStatus");

// Load sanitized live infrastructure data from Azure.
async function loadInfrastructureData() {
  try {
    resourceTable.innerHTML =
      '<tr><td colspan="5">Loading Azure summary...</td></tr>';

    apiStatus.textContent = "Connecting";

    // Request the public summary without a Function key.
    const response = await fetch(API_URL, {
      cache: "no-store"
    });

    if (!response.ok) {
      throw new Error(`API request failed: ${response.status}`);
    }

    const data = await response.json();

    // Confirm that the API returned the expected public response.
    if (data.dataType !== "live-azure-public") {
      throw new Error("Unexpected API response format.");
    }

    // Update the main dashboard summary cards.
    resourceCount.textContent = data.summary.totalResources;
    resourceGroupCount.textContent = data.summary.resourceGroups;

    // Update the networking resource count.
    const categories = data.summary.resourceCategories || {};
    networkComponentCount.textContent = categories.networking ?? 0;

    // Update the API connection status.
    apiStatus.textContent = "Connected";

    // Render aggregate resource, networking, and monitoring information.
    renderResources(categories);
    updateNetworkingOverview(data.networking);
    renderNsgSummary(data.networking);
    renderMonitoring(data.monitoring);

  } catch (error) {
    console.error("Azure API error:", error);

    apiStatus.textContent = "Offline";

    resourceTable.innerHTML =
      '<tr><td colspan="5">Unable to retrieve public Azure data. Check the Function App and CORS configuration.</td></tr>';

    document.getElementById("networkResources").innerHTML =
      "<p>Networking information unavailable.</p>";

    document.getElementById("nsgCount").textContent = "--";

    document.getElementById("nsgRulesTable").innerHTML =
      '<tr><td colspan="9">Security summary unavailable.</td></tr>';

    showMonitoringError();
  }
}

// Display resource categories and counts instead of individual resources.
function renderResources(categories) {
  const categoryLabels = {
    networking: "Networking",
    security: "Security",
    monitoring: "Monitoring",
    storage: "Storage",
    other: "Other"
  };

  const rows = Object.entries(categoryLabels).map(([key, label]) => {
    const count = categories[key] ?? 0;

    return `
      <tr>
        <td>${escapeHTML(label)}</td>
        <td>Aggregate count</td>
        <td>Resource group scope</td>
        <td>Not disclosed</td>
        <td>${escapeHTML(count)}</td>
      </tr>
    `;
  });

  resourceTable.innerHTML = rows.join("");
}

// Display networking counts without exposing network configuration.
function updateNetworkingOverview(networking) {
  const container = document.getElementById("networkResources");

  if (!networking) {
    container.innerHTML =
      "<p>No networking summary available.</p>";
    return;
  }

  container.innerHTML = `
    <div class="network-summary">
      <h3>Networking summary</h3>
      <p>Virtual networks: ${escapeHTML(networking.virtualNetworkCount ?? 0)}</p>
      <p>Subnets: ${escapeHTML(networking.subnetCount ?? 0)}</p>
      <p>Network security groups: ${escapeHTML(networking.networkSecurityGroupCount ?? 0)}</p>
    </div>
  `;
}

// Display the number of NSGs without revealing their names or rules.
function renderNsgSummary(networking) {
  const count = networking?.networkSecurityGroupCount ?? 0;

  document.getElementById("nsgCount").textContent = count;

  document.getElementById("nsgRulesTable").innerHTML = `
    <tr>
      <td colspan="9">
        ${escapeHTML(count)} network security groups detected.
        Individual security rules are not exposed by the public endpoint.
      </td>
    </tr>
  `;
}

// Display aggregate Azure monitoring information.
function renderMonitoring(monitoring) {
  const status = document.getElementById("monitoringStatus");

  if (!monitoring || monitoring.status !== "available") {
    status.textContent = "Unavailable";
    status.className = "review";
    showMonitoringError();
    return;
  }

  // Update monitoring summary cards.
  document.getElementById("workspaceCount").textContent =
    monitoring.workspaceCount ?? 0;

  document.getElementById("metricAlertCount").textContent =
    monitoring.metricAlertCount ?? 0;

  document.getElementById("activityAlertCount").textContent =
    monitoring.activityLogAlertCount ?? 0;

  document.getElementById("actionGroupCount").textContent =
    monitoring.actionGroupCount ?? 0;

  status.textContent = "Available";
  status.className = "configured";

  // Show aggregate workspace information.
  document.getElementById("workspaceTable").innerHTML = `
    <tr>
      <td colspan="4">
        ${escapeHTML(monitoring.workspaceCount ?? 0)}
        Log Analytics workspaces detected.
        Individual workspace details are not publicly exposed.
      </td>
    </tr>
  `;

  // Show aggregate metric alert information.
  document.getElementById("metricAlertsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${escapeHTML(monitoring.metricAlertCount ?? 0)}
        metric alerts detected.
        Individual alert configurations are not publicly exposed.
      </td>
    </tr>
  `;

  // Show aggregate Activity Log alert information.
  document.getElementById("activityAlertsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${escapeHTML(monitoring.activityLogAlertCount ?? 0)}
        Activity Log alerts detected.
        Individual alert conditions are not publicly exposed.
      </td>
    </tr>
  `;

  // Show aggregate action group information.
  document.getElementById("actionGroupsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${escapeHTML(monitoring.actionGroupCount ?? 0)}
        action groups detected.
        Individual notification configurations are not publicly exposed.
      </td>
    </tr>
  `;
}

// Display monitoring errors without hiding the rest of the dashboard.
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

  document.getElementById("workspaceCount").textContent = "--";
  document.getElementById("metricAlertCount").textContent = "--";
  document.getElementById("activityAlertCount").textContent = "--";
  document.getElementById("actionGroupCount").textContent = "--";
}

// Escape text before inserting it into HTML.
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

// Retrieve live Azure summary data when the dashboard opens.
loadInfrastructureData();
