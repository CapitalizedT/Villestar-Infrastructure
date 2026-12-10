
import json
import logging
import subprocess

import azure.functions as func
from azure.identity import DefaultAzureCredential
from azure.mgmt.resource.resources import ResourceManagementClient
from azure.mgmt.network import NetworkManagementClient
from azure.mgmt.monitor import MonitorManagementClient


# Initialize the Azure Functions application.
app = func.FunctionApp(http_auth_level=func.AuthLevel.FUNCTION)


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


@app.route(route="resources", methods=["GET"])
def get_resources(req: func.HttpRequest) -> func.HttpResponse:
    try:
        # Get the active Azure subscription ID.
        account = subprocess.run(
            ["az", "account", "show", "--query", "id", "-o", "tsv"],
            capture_output=True,
            text=True,
            check=True
        )

        subscription_id = account.stdout.strip()

        # Authenticate using available Azure credentials.
        credential = DefaultAzureCredential()

        # Create Azure management clients.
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

        # Retrieve all visible Azure resources.
        resources = []

        for resource in resource_client.resources.list():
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

        # Retrieve Azure resource groups.
        resource_groups = list(resource_client.resource_groups.list())

        # -------------------------------------------------
        # NETWORKING
        # -------------------------------------------------

        # Find the deployed virtual network.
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
            vnet_resource_group = vnet_resource["resourceGroup"]

            # Retrieve the virtual network.
            vnet = network_client.virtual_networks.get(
                vnet_resource_group,
                vnet_resource["name"]
            )

            # Retrieve its subnets.
            subnets = network_client.subnets.list(
                vnet_resource_group,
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

        # Retrieve all Network Security Groups.
        network_security_groups = []

        for resource in resources:
            if (
                resource["type"].lower()
                != "microsoft.network/networksecuritygroups"
            ):
                continue

            nsg_resource_group = resource["resourceGroup"]

            nsg = network_client.network_security_groups.get(
                nsg_resource_group,
                resource["name"]
            )

            # Retrieve custom security rules.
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
                "resourceGroup": nsg_resource_group,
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
            # Find Log Analytics workspaces in the inventory.
            workspaces = [
                {
                    "name": resource["name"],
                    "resourceGroup": resource["resourceGroup"],
                    "location": resource["location"],
                    "type": resource["type"]
                }
                for resource in resources
                if resource["type"].lower()
                == "microsoft.operationalinsights/workspaces"
            ]

            monitoring_data["workspaces"] = workspaces

            # Retrieve metric alert definitions.
            metric_alerts = monitor_client.metric_alerts.list_by_subscription()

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

            # Retrieve Activity Log alert definitions.
            activity_alerts = (
                monitor_client.activity_log_alerts.list_by_subscription_id()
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

            # Retrieve action groups.
            action_groups = (
                monitor_client.action_groups.list_by_subscription_id()
            )

            for group in action_groups:
                # Count configured receiver types without exposing
                # email addresses, phone numbers, or webhook URLs.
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
                    "resourceGroup": get_resource_group(group.id),
                    "enabled": get_value(group, "enabled"),
                    "shortName": get_value(group, "group_short_name"),
                    "receiverCount": receiver_count
                })

        except Exception:
            # Preserve inventory and networking if monitoring retrieval fails.
            logging.exception("Failed to retrieve Azure monitoring data.")

            monitoring_data["status"] = "unavailable"
            monitoring_data["error"] = (
                "Unable to retrieve all monitoring information. "
                "Check Azure permissions and monitoring API access."
            )

        # -------------------------------------------------
        # API RESPONSE
        # -------------------------------------------------

        response_data = {
            "subscription": subscription_id,
            "dataType": "live-azure",
            "summary": {
                "totalResources": len(resources),
                "resourceGroups": len(resource_groups)
            },
            "resources": resources,
            "networking": networking_data,
            "monitoring": monitoring_data
        }

        return func.HttpResponse(
            body=json.dumps(response_data, indent=2),
            status_code=200,
            mimetype="application/json"
        )

    except Exception:
        logging.exception("Failed to retrieve Azure resources.")

        return func.HttpResponse(
            body=json.dumps({
                "error": "Unable to retrieve Azure resources."
            }),
            status_code=500,
            mimetype="application/json"
        )
