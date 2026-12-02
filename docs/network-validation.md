
# Villestar Infrastructure — Network Validation

## 1. Virtual Network

- Name: vnet-villestar-prod
- Address Space: 10.10.0.0/16
- Region: East US 2
- Validation: Verified using Azure CLI

## 2. Subnet Addressing

| Subnet | Address Range |
|---|---|
| snet-web | 10.10.1.0/24 |
| snet-application | 10.10.2.0/24 |
| snet-database | 10.10.3.0/24 |
| snet-management | 10.10.4.0/24 |

## 3. Network Security Groups

| Subnet | NSG |
|---|---|
| Web | nsg-villestar-web |
| Application | nsg-villestar-app |
| Database | nsg-villestar-db |
| Management | nsg-villestar-mgmt |

## 4. Intended Traffic Flows

| Source | Destination | Port | Purpose |
|---|---|---|---|
| Internet | Web | TCP 80 | HTTP |
| Internet | Web | TCP 443 | HTTPS |
| Web | Application | TCP 8080 | Application traffic |
| Application | Database | TCP 1433 | Database traffic |
| Management | Workload subnets | TCP 22, 3389 | Administrative access |

## 5. Routing

- Three workload route tables configured.
- Each route table is intended for its corresponding subnet.
- No custom routes configured.
- Azure system routes handle default routing.

## 6. Validation Summary

- [x] VNet address space verified
- [x] Four subnet ranges verified
- [x] Four NSG associations verified
- [x] Application NSG inspected
- [x] Database NSG inspected
- [x] Management NSG inspected
- [x] Route table associations inspected
