# Incident Report: Suspected Compromised Account (Lab Exercise)

| | |
|---|---|
| **Account** | maria.lopez (test user) |
| **Systems** | Active Directory and AWS |
| **Date** | December 30, 2026 (evening, US Eastern) |
| **Severity** | Medium |
| **Status** | Contained |
| **Type** | Exercise. I performed every action myself. |

All times are UTC. Events after midnight UTC are dated December 31.

## Summary
The account had four failed domain logins, followed about two hours later by a successful AWS sign-in and a view of the S3 bucket list. That pattern needs checking but does not prove a compromise. I treated the account as compromised to test containment in both systems.

## What was seen
| Time | System | Activity |
|---|---|---|
| 20:38:17 - 20:45:43 | AD | Four failed domain logins from 172.31.28.6 |
| 22:50:40 | AWS | Password check: success |
| 22:51:45 | AWS | Password check: failure |
| 22:52:03 | AWS | Password check: success |
| 22:54:19 | AWS | Signed in and registered an MFA device |
| 22:55:57 | AWS | Viewed the S3 bucket list |

## Containment
| Time | Action or result |
|---|---|
| 01:19:14 | Signed in to AWS with password and MFA code to start the test |
| 01:20:21 | AD account disabled |
| 01:21:47 | S3 bucket list still loaded, 86 seconds later |
| 01:25:31 | AWS sign-in session ended |
| 01:25:44 | S3 bucket list still loaded, 13 seconds later |
| 01:27:57 | Deny policy added to the permission set |
| 01:29:04 | S3 request refused (AccessDenied) |
| 01:30:40 | AWS user disabled |
| 01:34:09 | New sign-in attempted. It failed, and no successful sign-in was logged. |

## Finding
Disabling the AD account and ending the AWS session did not remove access that was already open. AWS account sessions run separately and last as long as the permission set allows, which was one hour here. The deny policy was the step that stopped access.

AWS access was still working at 01:25:44, more than five minutes after the AD account was disabled. CloudTrail shows that all four S3 requests in this test came from maria.lopez.

## Recommended response order
1. Apply a deny policy limited to the user's ID.
2. Disable the AD account.
3. End the user's AWS sessions.
4. Disable the AWS user and remove their account assignments.
5. Reset the password and review registered MFA devices.
6. Review what the account did in both systems.
7. Contact the user by phone or in person, not by email.

## Escalation
In a real SOC, a Tier 1 analyst would escalate this once the AWS sign-in could not be confirmed with the user.
