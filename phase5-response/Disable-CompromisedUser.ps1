param(
  [Parameter(Mandatory)][string]$Username,
  [Parameter(Mandatory)][string]$Reason
)
$ErrorActionPreference = "Stop"
if ($Username -in "Administrator","krbtgt") { throw "Refusing to disable a critical account." }

$before = Get-ADUser $Username -Properties MemberOf
Disable-ADAccount -Identity $Username
$after = Get-ADUser $Username

$record = [pscustomobject]@{
  TimeUTC    = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss")
  Username   = $Username
  WasEnabled = $before.Enabled
  NowEnabled = $after.Enabled
  Groups     = ($before.MemberOf -join "; ")
  Reason     = $Reason
  Analyst    = $env:USERNAME
}
$record | Export-Csv C:\IR\containment-log.csv -Append -NoTypeInformation
$record
Write-Warning "AD only. AWS access must be removed separately in IAM Identity Center."
