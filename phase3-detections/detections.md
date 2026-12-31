# Detections

Three Splunk alerts on the domain controller's Security log. Each runs every 5 minutes and stops searching 3 minutes in the past, because events can reach Splunk late.

| ID | Name | ATT&CK | Status |
|---|---|---|---|
| SOC-07 | Password Spray | T1110.003 | Ignores one user's mistakes; not yet fired |
| SOC-08 | Service Account Ticket Request | T1558.003 | Logic tested with synthetic data; not yet fired |
| SOC-09 | Privileged Group Change | T1098.007 | Fired |

## SOC-07 Password Spray
**Purpose:** finds one computer failing to log in to many different accounts.

```text
index=windows host=DC01 EventCode=4771 earliest=-13m@m latest=-3m@m
| stats dc(Account_Name) AS users, count AS failures, values(Account_Name) AS accounts by Client_Address
| where users>=5
```

**Why it is better than SOC-01:** SOC-01 from my first lab counts failures, so one person mistyping five times sets it off. SOC-07 counts different accounts.

**Test:** four failed logins by one user returned no result, as intended (`3A-soc07-no-false-positive.png`). It has not been tested against five or more accounts.

**Limits:** a slow spray spread over hours would stay under the threshold. The search window overlaps between runs, so one event can alert twice. It covers Kerberos failures (4771) only, not NTLM (4776).

## SOC-08 Service Account Ticket Request
**Purpose:** finds requests for service account tickets, which attackers can try to crack offline (Kerberoasting).

```text
index=windows host=DC01 EventCode=4769 earliest=-8m@m latest=-3m@m
| where NOT like(Service_Name,"%$") AND lower(Service_Name)!="krbtgt"
| stats count, dc(Service_Name) AS services, values(Service_Name) AS requested, values(Ticket_Encryption_Type) AS encryption by Account_Name, Client_Address
```

**Baseline:** normal activity contained only computer accounts and `krbtgt`, all using AES (0x12) (`3C-soc08-baseline.png`).

**Why not just look for RC4:** a common rule alerts on encryption type 0x17. Updated domain controllers use AES by default, so that rule can miss the request.

**Test:** I used three made-up rows. The rule returned only the service account (`3C-soc08-logic-test.png`). Adding an RC4-only condition returned nothing (`3C-soc08-rc4-rule-misses.png`).

**Tuning:** in a real company people use these services all day. I would exclude each service's normal users, or alert when one person requests many services in a short time.

## SOC-09 Privileged Group Change
**Purpose:** finds anyone added to a highly privileged group.

```text
index=windows host=DC01 EventCode IN (4728, 4732, 4756) ("Domain Admins" OR "Enterprise Admins" OR "Administrators") earliest=-8m@m latest=-3m@m
| table _time, host, EventCode, Account_Name, Group_Name
```

**Gap it closes:** SOC-02 from my first lab looks for event 4732. Adding someone to Domain Admins creates 4728, which SOC-02 does not look for.

**Test:** I added a test user to Domain Admins at 21:43:47 UTC. The alert's 21:50:00 run caught it, about 6 minutes later (`3B-soc09-fired.png`, `3B-soc09-results.png`). I then removed the user and confirmed the group (`3B-soc09-cleanup.png`).
