import json
import logging
import os
import subprocess
import base64

import azure.functions as func
from azure.identity import DefaultAzureCredential
from azure.mgmt.resource.resources import ResourceManagementClient
from azure.mgmt.network import NetworkManagementClient
from azure.mgmt.monitor import MonitorManagementClient


# Initialize the Azure Functions application.
# Protected routes require a Function key by default.
app = func.FunctionApp(http_auth_level=func.AuthLevel.FUNCTION)


# Resource group containing the Villestar infrastructure.
RESOURCE_GROUP_NAME = os.getenv(
    "AZURE_RESOURCE_GROUP",
    "rg-villestar-lab"
)


def get_subscription_id():
    """
    Retrieve the subscription ID from application settings.

    Local development can fall back to the Azure CLI.
    Production must use the configured application setting.
    """

    subscription_id = os.getenv("AZURE_SUBSCRIPTION_ID")

    if subscription_id:
        return subscription_id

    # Azure Functions production environment.
    is_azure_host = bool(
        os.getenv("WEBSITE_INSTANCE_ID")
        or os.getenv("WEBSITE_SITE_NAME")
    )

    if is_azure_host:
        raise RuntimeError(
            "AZURE_SUBSCRIPTION_ID application setting is missing."
        )

    # Local development fallback using the Azure CLI.
    try:
        account = subprocess.run(
            ["az", "account", "show", "--query", "id", "-o", "tsv"],
            capture_output=True,
            text=True,
            check=True
        )

        subscription_id = account.stdout.strip()

        if not subscription_id:
            raise RuntimeError("Azure CLI returned an empty subscription ID.")

        return subscription_id

    except (subprocess.CalledProcessError, FileNotFoundError) as error:
        raise RuntimeError(
            "Unable to determine the Azure subscription. "
            "Sign in with Azure CLI or configure AZURE_SUBSCRIPTION_ID."
        ) from error


def get_resource_group(resource_id):
    """Extract the resource group from an Azure resource ID."""

    parts = resource_id.split("/")

    try:
        return parts[parts.index("resourceGroups") + 1]
    except (ValueError, IndexError):
        return None


def get_value(obj, attribute, default=None):
    """Safely retrieve an attribute from an Azure SDK object."""

    return getattr(obj, attribute, default)

def authorize_tenant(req):
    """
    Authorize detailed API access using the identity
    authenticated by Azure App Service Authentication.
    """

    # Local development does not have Easy Auth headers.
    is_azure_host = bool(
        os.getenv("WEBSITE_INSTANCE_ID")
        or os.getenv("WEBSITE_SITE_NAME")
    )

    if not is_azure_host:
        return True, None

    expected_tenant = os.getenv("AZURE_TENANT_ID")

    if not expected_tenant:
        logging.error("AZURE_TENANT_ID is not configured.")
        return False, 503

    principal_header = req.headers.get("X-MS-CLIENT-PRINCIPAL")

    if not principal_header:
        return False, 401

    try:
        decoded = base64.b64decode(principal_header)
        principal = json.loads(decoded)

        if principal.get("auth_typ", "").lower() != "aad":
            return False, 401

        claims = principal.get("claims", [])

        tenant_claim_names = {
            "tid",
            "http://schemas.microsoft.com/identity/claims/tenantid"
        }

        tenant_id = next(
            (
                claim.get("val")
                for claim in claims
                if claim.get("typ") in tenant_claim_names
            ),
            None
        )

        if not tenant_id:
            return False, 403

        if tenant_id.lower() != expected_tenant.lower():
            return False, 403

        return True, None

    except (ValueError, TypeError, KeyError):
        logging.warning("Unable to parse authenticated user identity.")
        return False, 401

def get_azure_data():
    """Retrieve Azure inventory scoped to the configured resource group."""

    subscription_id = get_subscription_id()

    # DefaultAzureCredential supports Azure CLI locally
    # and Managed Identity when deployed to Azure.
    credential = DefaultAzureCredential()

    resource_client = ResourceManagementClient(
        credential,
        subscription_id
    )

    network_client = NetworkManagementClient(
        credential,
        subscription_id
    )

    monitor_client = MonitorManagementClient(
        credential,
        subscription_id
    )

    # Verify the configured resource group exists.
    resource_client.resource_groups.get(RESOURCE_GROUP_NAME)

    # Retrieve resources from this resource group only.
    resources = []

    for resource in resource_client.resources.list_by_resource_group(
        RESOURCE_GROUP_NAME
    ):
        properties = get_value(resource, "properties")

        resources.append({
            "id": resource.id,
            "name": resource.name,
            "type": resource.type,
            "location": resource.location,
            "resourceGroup": get_resource_group(resource.id),
            "provisioningState": get_value(
                properties,
                "provisioning_state"
            )
        })

    # -------------------------------------------------
    # NETWORKING
    # -------------------------------------------------

    vnet_resource = next(
        (
            resource for resource in resources
            if resource["type"].lower()
            == "microsoft.network/virtualnetworks"
        ),
        None
    )

    networking_data = None

    if vnet_resource:
        vnet = network_client.virtual_networks.get(
            RESOURCE_GROUP_NAME,
            vnet_resource["name"]
        )

        subnets = network_client.subnets.list(
            RESOURCE_GROUP_NAME,
            vnet_resource["name"]
        )

        networking_data = {
            "name": vnet.name,
            "location": vnet.location,
            "addressPrefixes": (
                vnet.address_space.address_prefixes
                if vnet.address_space
                and vnet.address_space.address_prefixes
                else []
            ),
            "subnets": [
                {
                    "name": subnet.name,
                    "addressPrefix": subnet.address_prefix,
                    "networkSecurityGroup": (
                        subnet.network_security_group.id.split("/")[-1]
                        if subnet.network_security_group
                        else None
                    )
                }
                for subnet in subnets
            ]
        }

    # Retrieve NSGs from the configured resource group.
    network_security_groups = []

    for resource in resources:
        if (
            resource["type"].lower()
            != "microsoft.network/networksecuritygroups"
        ):
            continue

        nsg = network_client.network_security_groups.get(
            RESOURCE_GROUP_NAME,
            resource["name"]
        )

        rules = [
            {
                "name": rule.name,
                "priority": rule.priority,
                "direction": rule.direction,
                "access": rule.access,
                "protocol": rule.protocol,
                "source": rule.source_address_prefix,
                "destination": rule.destination_address_prefix,
                "destinationPort": rule.destination_port_range
            }
            for rule in (nsg.security_rules or [])
        ]

        network_security_groups.append({
            "name": nsg.name,
            "resourceGroup": RESOURCE_GROUP_NAME,
            "securityRules": rules
        })

    if networking_data is None:
        networking_data = {}

    networking_data["networkSecurityGroups"] = (
        network_security_groups
    )

    # -------------------------------------------------
    # MONITORING
    # -------------------------------------------------

    monitoring_data = {
        "status": "available",
        "workspaces": [],
        "metricAlerts": [],
        "activityLogAlerts": [],
        "actionGroups": [],
        "error": None
    }

    try:
        monitoring_data["workspaces"] = [
            {
                "name": resource["name"],
                "resourceGroup": RESOURCE_GROUP_NAME,
                "location": resource["location"],
                "type": resource["type"]
            }
            for resource in resources
            if resource["type"].lower()
            == "microsoft.operationalinsights/workspaces"
        ]

        # Retrieve metric alerts in this resource group only.
        metric_alerts = (
            monitor_client.metric_alerts.list_by_resource_group(
                RESOURCE_GROUP_NAME
            )
        )

        for alert in metric_alerts:
            criteria = get_value(alert, "criteria")
            all_of = get_value(criteria, "all_of", []) or []

            monitoring_data["metricAlerts"].append({
                "name": alert.name,
                "description": get_value(alert, "description"),
                "enabled": get_value(alert, "enabled"),
                "severity": get_value(alert, "severity"),
                "scopes": get_value(alert, "scopes", []) or [],
                "criteria": [
                    {
                        "metricName": get_value(rule, "metric_name"),
                        "operator": get_value(rule, "operator"),
                        "threshold": get_value(rule, "threshold"),
                        "timeAggregation": get_value(
                            rule,
                            "time_aggregation"
                        )
                    }
                    for rule in all_of
                ],
                "actionGroupCount": len(
                    get_value(alert, "actions", []) or []
                )
            })

        # Retrieve Activity Log alerts in this resource group only.
        activity_alerts = (
            monitor_client.activity_log_alerts.list_by_resource_group(
                RESOURCE_GROUP_NAME
            )
        )

        for alert in activity_alerts:
            condition = get_value(alert, "condition")
            all_of = get_value(condition, "all_of", []) or []
            action_list = get_value(alert, "actions")
            action_groups = (
                get_value(action_list, "action_groups", []) or []
            )

            monitoring_data["activityLogAlerts"].append({
                "name": alert.name,
                "description": get_value(alert, "description"),
                "enabled": get_value(alert, "enabled"),
                "scopes": get_value(alert, "scopes", []) or [],
                "conditions": [
                    {
                        "field": get_value(item, "field"),
                        "equals": get_value(item, "equals"),
                        "containsAny": get_value(
                            item,
                            "contains_any"
                        )
                    }
                    for item in all_of
                ],
                "actionGroupCount": len(action_groups)
            })

        # Retrieve action groups in this resource group only.
        action_groups = (
            monitor_client.action_groups.list_by_resource_group(
                RESOURCE_GROUP_NAME
            )
        )

        for group in action_groups:
            receiver_types = [
                "email_receivers",
                "sms_receivers",
                "webhook_receivers",
                "azure_app_push_receivers",
                "automation_runbook_receivers",
                "voice_receivers",
                "logic_app_receivers",
                "azure_function_receivers",
                "arm_role_receivers"
            ]

            receiver_count = sum(
                len(get_value(group, receiver_type, []) or [])
                for receiver_type in receiver_types
            )

            monitoring_data["actionGroups"].append({
                "name": group.name,
                "resourceGroup": RESOURCE_GROUP_NAME,
                "enabled": get_value(group, "enabled"),
                "shortName": get_value(group, "group_short_name"),
                "receiverCount": receiver_count
            })

    except Exception:
        logging.exception("Failed to retrieve Azure monitoring data.")

        monitoring_data["status"] = "unavailable"
        monitoring_data["error"] = (
            "Unable to retrieve all monitoring information. "
            "Check resource-group permissions and monitoring API access."
        )

    # Return the complete infrastructure response.
    return {
        "subscription": subscription_id,
        "dataType": "live-azure",
        "summary": {
            "totalResources": len(resources),
            "resourceGroups": 1
        },
        "resources": resources,
        "networking": networking_data,
        "monitoring": monitoring_data
    }


def json_response(data, status_code=200):
    """Return a consistent JSON HTTP response."""

    return func.HttpResponse(
        body=json.dumps(data, indent=2),
        status_code=status_code,
        mimetype="application/json"
    )

@app.route(route="resources", methods=["GET"])
def get_resources(req: func.HttpRequest) -> func.HttpResponse:
    """Return detailed infrastructure data to authorized users."""

    authorized, status_code = authorize_tenant(req)

    if not authorized:
        if status_code == 503:
            return json_response({
                "error": "API authorization is not configured."
            }, 503)

        return json_response({
            "error": "Authentication or authorization required."
        }, status_code)

    try:
        return json_response(get_azure_data())

    except Exception:
        logging.exception("Failed to retrieve Azure resources.")

        return json_response({
            "error": "Unable to retrieve Azure resources."
        }, 500)

@app.route(
    route="public-summary",
    methods=["GET"],
    auth_level=func.AuthLevel.ANONYMOUS
)
def get_public_summary(req: func.HttpRequest) -> func.HttpResponse:
    """Public endpoint containing sanitized dashboard metrics only."""

    try:
        data = get_azure_data()

        resources = data["resources"]
        networking = data["networking"] or {}
        monitoring = data["monitoring"]

        resource_categories = {
            "networking": 0,
            "security": 0,
            "monitoring": 0,
            "storage": 0,
            "other": 0
        }

        for resource in resources:
            resource_type = resource["type"].lower()

            if resource_type.startswith("microsoft.network"):
                resource_categories["networking"] += 1

            elif (
                resource_type.startswith("microsoft.keyvault")
                or resource_type.startswith("microsoft.managedidentity")
            ):
                resource_categories["security"] += 1

            elif (
                resource_type.startswith("microsoft.insights")
                or resource_type.startswith(
                    "microsoft.operationalinsights"
                )
            ):
                resource_categories["monitoring"] += 1

            elif resource_type.startswith("microsoft.storage"):
                resource_categories["storage"] += 1

            else:
                resource_categories["other"] += 1

        public_data = {
            "dataType": "live-azure-public",
            "summary": {
                "totalResources": len(resources),
                "resourceGroups": data["summary"]["resourceGroups"],
                "resourceCategories": resource_categories
            },
            "networking": {
                "virtualNetworkCount": 1 if networking.get("name") else 0,
                "subnetCount": len(networking.get("subnets", [])),
                "networkSecurityGroupCount": len(
                    networking.get("networkSecurityGroups", [])
                )
            },
            "monitoring": {
                "status": monitoring["status"],
                "workspaceCount": len(monitoring["workspaces"]),
                "metricAlertCount": len(monitoring["metricAlerts"]),
                "activityLogAlertCount": len(
                    monitoring["activityLogAlerts"]
                ),
                "actionGroupCount": len(monitoring["actionGroups"])
            }
        }

        return json_response(public_data)

    except Exception:
        logging.exception("Failed to retrieve public Azure summary.")

        return json_response({
            "error": "Unable to retrieve public dashboard summary."
        }, 500)
