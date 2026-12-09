
# Villestar Infrastructure Dashboard

A read-only portfolio dashboard for presenting the Villestar Azure/Terraform environment.

## Project Status

Initial frontend implementation.

The dashboard currently uses synthetic sample data stored in `data/infrastructure.json`.

It is not connected to Azure and does not display live resource health.

## Technology Stack

- HTML
- CSS
- JavaScript
- JSON
- Azure Static Web Apps (planned hosting)
- GitHub

## Project Structure

```text
dashboard/
├── index.html
├── style.css
├── script.js
├── README.md
├── assets/
│   ├── logo.svg
│   └── favicon.svg
└── data/
    └── infrastructure.json
```

## Running Locally

Open a terminal inside the dashboard directory.

Run:

```bash
python -m http.server 8000
```

Open your browser:

http://localhost:8000

## Security Considerations

- Never put Azure credentials or access tokens in frontend files.
- Never publish Terraform state files.
- Avoid exposing sensitive subscription or network information.
- Live Azure data will require a secure backend and appropriate identity controls.

## Future Development

1. Complete dashboard interface.
2. Align dashboard inventory with Terraform resources.
3. Add infrastructure architecture visualization.
4. Integrate secure, read-only Azure data access.
5. Add monitoring and deployment information.
6. Deploy using Azure Static Web Apps.
