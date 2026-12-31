# Hybrid Identity SOC Detection Lab

One person often has two logins: one in Active Directory (AD) and one in the cloud. This lab detects suspicious identity activity in AD, follows the same person into AWS, and tests what it really takes to lock them out of both.

**Author:** Dominic Isley

![One timeline across AD and AWS](phase4-aws-bridge/evidence/4C-hybrid-timeline.png)

## Main findings
1. **Disabling the AD account did not stop AWS access.** S3 was still loading more than five minutes later. Ending the AWS sign-in session did not stop it either: S3 loaded again 13 seconds after that. A deny policy blocked access, confirmed within 67 seconds.
2. **AWS sign-in events did not include the username.** They carried a user ID, so I built a lookup table in Splunk that links it to the AD account.
3. **First-time MFA registration needed only a password.** Someone with a stolen password could register their own device before the real user does.
4. **An RC4-only Kerberoasting rule would miss AES requests.** Every service ticket in my lab used AES, so my rule looks at which service is requested instead.

## Scenario and business problem
SecureCloud Financial Services (a fictional company) runs AD for staff and AWS for cloud work. Security staff watch the two systems separately. If an account is compromised, they need to see activity in both places and remove access from both.

## The risk
A responder disables the AD account and closes the ticket, while the same person keeps working in AWS.

## What I built
| Phase | Work |
|---|---|
| 1. Domain | Windows Server 2022 domain controller, domain-joined Windows host, test users and a service account |
| 2. Logging | Audit policy through Group Policy, Sysmon, and log forwarding to Splunk |
| 3. Detections | Three scheduled alerts for AD identity activity: [detections](phase3-detections/detections.md) |
| 4. AWS bridge | Matching user in IAM Identity Center, CloudTrail events in Splunk, one timeline |
| 5. Response | Containment test and a PowerShell script: [incident report](phase5-response/incident-report.md), [script](phase5-response/Disable-CompromisedUser.ps1) |

This builds on my [Splunk SOC lab](https://github.com/DominicCloudProjects/splunk-soc-monitoring-lab), which supplied the Splunk server and the Windows host.

## Detection status
| ID | Detects | Status |
|---|---|---|
| SOC-07 | Password spray | Correctly ignored one user's repeated mistakes. Has not fired yet. |
| SOC-08 | Service account ticket request | Logic tested with synthetic data. Has not fired yet. |
| SOC-09 | Privileged group change | Fired on a real test change |

## Containment evidence
![CloudTrail containment order](phase5-response/evidence/5A-cloudtrail-containment.png)

## Recommendations
1. Put both systems in the response checklist. Disabling AD alone is not containment.
2. Prepare a deny policy in advance, limited to one user ID, and apply it first.
3. For users with no MFA device, require an emailed code or block sign-in until an administrator helps.
4. Alert on new MFA device registration and confirm it with the user.
5. Keep a maintained table that matches AD accounts to cloud user IDs.

## Honest limits
- AD and AWS were **not federated**. I created matching accounts, so AD changes were never expected to reach AWS automatically.
- All activity was my own testing. No real attack took place.
- CloudTrail events were exported and uploaded by hand, so the AWS side is not monitored in near-real time.
- A Windows Server acted as the workstation.
- This is a small lab. The thresholds would need tuning in a real company.

## Skills practiced
Active Directory, Group Policy, Kerberos logging, Splunk SPL, detection testing, AWS IAM Identity Center, CloudTrail, MFA, incident response and PowerShell.

## More
[Architecture](docs/architecture.md) | [Lessons learned](docs/lessons-learned.md)
