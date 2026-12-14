
// Public Azure Function endpoint.
// Returns sanitized infrastructure counts only.
const API_URL =
  "https://villestar-api-bhebfzcuhbh9cwc6.eastus2-01.azurewebsites.net/api/public-summary";

// Dashboard elements.
const resourceTable = document.getElementById("resourceTable");
const refreshButton = document.getElementById("refreshButton");
const resourceCount = document.getElementById("resourceCount");
const resourceGroupCount = document.getElementById("resourceGroupCount");
const networkComponentCount = document.getElementById("networkComponentCount");
const apiStatus = document.getElementById("apiStatus");

// Load live infrastructure data from Azure.
async function loadInfrastructureData() {
  try {
    refreshButton.disabled = true;
    resourceTable.innerHTML =
      '<tr><td colspan="5">Loading Azure summary...</td></tr>';

    apiStatus.textContent = "Connecting";

    const response = await fetch(API_URL, {
      cache: "no-store"
    });

    if (!response.ok) {
      throw new Error(`API request failed: ${response.status}`);
    }

    const data = await response.json();

    if (data.dataType !== "live-azure-public") {
      throw new Error("Unexpected API response format.");
    }

    // Update infrastructure summary cards.
    resourceCount.textContent = data.summary.totalResources;
    resourceGroupCount.textContent = data.summary.resourceGroups;

    const categories = data.summary.resourceCategories || {};

    networkComponentCount.textContent =
      categories.networking ?? 0;

    apiStatus.textContent = "Connected";

    // Render public infrastructure information.
    renderResources(categories);
    updateNetworkingOverview(data.networking);
    renderNsgSummary(data.networking);
    renderMonitoring(data.monitoring);

    // Record when the dashboard was last refreshed.
    updateRefreshTimestamp();

  } catch (error) {
    console.error("Azure API error:", error);

    apiStatus.textContent = "Offline";

    resourceTable.innerHTML =
      '<tr><td colspan="5">Unable to retrieve public Azure data.</td></tr>';

    document.getElementById("networkResources").innerHTML =
      "<p>Networking information unavailable.</p>";

    document.getElementById("nsgCount").textContent = "--";

    document.getElementById("nsgRulesTable").innerHTML =
      '<tr><td colspan="9">Security summary unavailable.</td></tr>';

    showMonitoringError();

  } finally {
    refreshButton.disabled = false;
  }
}

// Display aggregate resource category counts.
function renderResources(categories) {
  const categoryLabels = {
    networking: "Networking",
    security: "Security",
    monitoring: "Monitoring",
    storage: "Storage",
    other: "Other"
  };

  resourceTable.innerHTML = Object.entries(categoryLabels)
    .map(([key, label]) => `
      <tr>
        <td>${escapeHTML(label)}</td>
        <td>Aggregate count</td>
        <td>Resource group scope</td>
        <td>Not disclosed</td>
        <td>${escapeHTML(categories[key] ?? 0)}</td>
      </tr>
    `)
    .join("");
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

// Display NSG counts without revealing individual rules.
function renderNsgSummary(networking) {
  const count = networking?.networkSecurityGroupCount ?? 0;

  document.getElementById("nsgCount").textContent = count;

  document.getElementById("nsgRulesTable").innerHTML = `
    <tr>
      <td colspan="9">
        ${escapeHTML(count)} network security groups detected.
        Individual security rules are not publicly exposed.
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

  const values = {
    workspaceCount: monitoring.workspaceCount ?? 0,
    metricAlertCount: monitoring.metricAlertCount ?? 0,
    activityAlertCount: monitoring.activityLogAlertCount ?? 0,
    actionGroupCount: monitoring.actionGroupCount ?? 0
  };

  document.getElementById("workspaceCount").textContent =
    values.workspaceCount;

  document.getElementById("metricAlertCount").textContent =
    values.metricAlertCount;

  document.getElementById("activityAlertCount").textContent =
    values.activityAlertCount;

  document.getElementById("actionGroupCount").textContent =
    values.actionGroupCount;

  status.textContent = "Available";
  status.className = "configured";

  document.getElementById("workspaceTable").innerHTML = `
    <tr>
      <td colspan="4">
        ${values.workspaceCount} Log Analytics workspaces detected.
        Individual workspace details are not publicly exposed.
      </td>
    </tr>
  `;

  document.getElementById("metricAlertsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${values.metricAlertCount} metric alerts detected.
        Individual alert configurations are not publicly exposed.
      </td>
    </tr>
  `;

  document.getElementById("activityAlertsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${values.activityAlertCount} Activity Log alerts detected.
        Individual alert conditions are not publicly exposed.
      </td>
    </tr>
  `;

  document.getElementById("actionGroupsTable").innerHTML = `
    <tr>
      <td colspan="5">
        ${values.actionGroupCount} action groups detected.
        Individual notification configurations are not publicly exposed.
      </td>
    </tr>
  `;
}

// Display monitoring errors without hiding the rest of the dashboard.
function showMonitoringError() {
  const status = document.getElementById("monitoringStatus");

  status.textContent = "Unavailable";
  status.className = "review";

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

// Update the last-refreshed timestamp if the HTML element exists.
function updateRefreshTimestamp() {
  const timestamp = document.getElementById("lastUpdated");

  if (timestamp) {
    timestamp.textContent =
      `Last updated: ${new Date().toLocaleString()}`;
  }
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

// Refresh the dashboard when requested.
refreshButton.addEventListener("click", loadInfrastructureData);

// Retrieve live Azure summary data when the dashboard opens.
loadInfrastructureData();
