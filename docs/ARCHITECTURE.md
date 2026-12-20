# Architecture and design decisions
```mermaid
flowchart LR
  Operator["Administrator / Azure CLI"] --> ARM["Azure Resource Manager"]
  ARM --> RG
  subgraph RG["Isolated lab resource group"]
    subgraph VNET["VNet 10.40.0.0/16"]
      subgraph C["Compute subnet 10.40.1.0/24 • deny unsolicited inbound"]
        VM["Linux VM • SSH key • system identity"]
      end
      subgraph P["Private endpoint subnet 10.40.2.0/24"]
        PE1["Blob private endpoint"]
        PE2["Vault private endpoint"]
      end
      VM --> PE1
      VM --> PE2
    end
    PE1 --> ST["Storage • Entra RBAC • public off"]
    PE2 --> KV["Key Vault • RBAC • public off"]
    DNS["Private DNS zones"] --- P
    ST --> LOG["Log Analytics"]
    KV --> LOG
    VM --> ALERT["CPU metric alert"]
  end
```
Default private subnet has no internet egress; optional static public IP provides outbound, while NSG denies unsolicited inbound. This is not an egress firewall. A production design would use approved NAT/firewall, Bastion or private admin connectivity, backups and centralized governance.
