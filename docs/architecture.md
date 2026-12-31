# Architecture

```mermaid
flowchart LR
  admin["Analyst workstation"]
  subgraph vpc["AWS us-east-1"]
    dc["dc01<br/>Domain controller<br/>securecloud.test"]
    win["lab-windows<br/>Domain-joined host"]
    spl["splunk-server<br/>Splunk Enterprise"]
  end
  subgraph id["AWS identity"]
    idc["IAM Identity Center"]
    ct["CloudTrail Event history"]
  end
  win -->|"domain logins, DNS"| dc
  dc -->|"9997 logs"| spl
  win -->|"9997 logs"| spl
  admin -->|"sign-in"| idc
  idc --> ct
  ct -.->|"manual export"| spl
```

## Components
| Component | Detail |
|---|---|
| dc01 | Windows Server 2022, t3.medium, AD, DNS, Sysmon, Splunk Universal Forwarder |
| lab-windows | Windows Server 2022, t3.medium, used as the workstation |
| splunk-server | Ubuntu 24.04, t3.large, Splunk Enterprise 10.9 |
| IAM Identity Center | Matching user with a view-only, one-hour permission set |

## Network rules
| Security group | Port | Allowed from |
|---|---|---|
| dc-01-sg | 3389 | My IP address only |
| dc-01-sg | All | The lab-windows security group |
| lab-windows-sg | 3389 | My IP address only |
| splunk-server-sg | 22, 8000 | My IP address only |
| splunk-server-sg | 9997 | The lab-windows and dc01 security groups |

No rule allows access from the whole internet. The "All" rule on the domain controller was a lab shortcut. A real network would allow only the ports AD needs.

## Data in Splunk
| Index | Source |
|---|---|
| `windows` | Windows Security and PowerShell logs |
| `sysmon` | Sysmon logs |
| `aws` | Exported CloudTrail events |

`identity_map.csv` is a lookup table that links an AD username to an AWS user ID.
