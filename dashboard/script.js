
// This dashboard currently uses local sample data.
const resourceTable = document.getElementById("resourceTable");
const refreshButton = document.getElementById("refreshButton");
const resourceCount = document.getElementById("resourceCount");

// Load the infrastructure data from the JSON file.
async function loadInfrastructureData() {
  try {
    const response = await fetch("data/infrastructure.json");

    if (!response.ok) {
      throw new Error("Could not load sample infrastructure data.");
    }

    const data = await response.json();

    renderResources(data.resources);

    resourceCount.textContent = data.summary.totalResources;

  } catch (error) {
    resourceTable.innerHTML = `
      <tr>
        <td colspan="4">
          Unable to load sample data.
          Open this folder using a local development server.
        </td>
      </tr>
    `;

    console.error(error);
  }
}

// Display the resources inside the HTML table.
function renderResources(resources) {
  resourceTable.innerHTML = "";

  resources.forEach((resource) => {
    const row = document.createElement("tr");

    row.innerHTML = `
      <td>${escapeHTML(resource.name)}</td>
      <td>${escapeHTML(resource.type)}</td>
      <td>${escapeHTML(resource.area)}</td>
      <td>
        <span class="status-label">
          ${escapeHTML(resource.status)}
        </span>
      </td>
    `;

    resourceTable.appendChild(row);
  });
}

// Escape special characters before inserting data into HTML.
function escapeHTML(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#039;"
  })[character]);
}

// Refresh the sample data when the button is clicked.
refreshButton.addEventListener("click", () => {
  loadInfrastructureData();
});

// Load the data when the dashboard opens.
loadInfrastructureData();
