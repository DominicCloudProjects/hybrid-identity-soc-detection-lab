# Lessons Learned

## Troubleshooting
- **Remote Desktop said the server was off, but it was running.** The security group rule was saved for IPv6 and I was connecting over IPv4. I deleted the rule and added a new one.
- **The Windows host could not find the domain.** The domain controller's rule pointed to the wrong source. Testing DNS and port 389 before joining showed the problem early.
- **A missing event was not a logging failure.** My first failed login did not show in my first Splunk search. I repeated the test, checked the domain controller and Splunk, and found that the first event had most likely arrived late.
- **AWS events were stored five hours in the future.** Splunk read UTC times as US Eastern, so "Last 24 hours" showed nothing. Searching all time found them. I set the time zone to UTC and uploaded the file again.
- **The first AWS upload went to the wrong index.** I had left the index on its default setting. I now check the review page before submitting.

## Security
- **Containment has to cover every system.** Disabling AD left AWS open.
- **Ending a session is not the same as removing access.** The AWS account session kept working until I denied it.
- **Check the order of events in the logs.** I first thought ending the session had blocked access. CloudTrail showed that it was the deny policy.
- **A username search can miss activity.** AWS sign-in events used an ID instead of a name.
- **Read what the log says about MFA.** The first sign-in showed a device being registered, not an MFA code being checked.

## Detection
- **Learn normal first.** The baseline showed that every ticket used AES, which changed how I wrote SOC-08.
- **Say how each rule was tested.** Only SOC-09 has fired on a real event.

## What I would do differently
- Federate AD with AWS so there is one identity to manage.
- Send CloudTrail to Splunk automatically.
- Allow only the ports AD needs on the domain controller.
- Prepare the deny policy before it is needed.
- Test SOC-07 and SOC-08 with controlled activity in the lab.
