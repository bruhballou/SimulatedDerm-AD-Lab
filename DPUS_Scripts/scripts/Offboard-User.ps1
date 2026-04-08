param (
    [string]$SamAccountName,
    [string]$Reason
)

$User = Get-ADUser -Identity $SamAccountName -Properties Name, Department, Title, MemberOf, DistinguishedName

$FullName = $User.Name
$Department = $User.Department
$Title = $User.Title

$Groups = Get-ADPrincipalGroupMembership -Identity $SamAccountName
foreach ($Group in $Groups) {
    if ($Group.Name -ne "Domain Users") {
        Remove-ADGroupMember -Identity $Group.Name -Members $SamAccountName -Confirm:$false
        Write-Host "Removed from group: $($Group.Name)" -ForegroundColor Yellow
    }
}

Disable-ADAccount -Identity $SamAccountName
Write-Host "Account disabled: $SamAccountName" -ForegroundColor Yellow

$DisabledOU = "OU=Disabled_Accounts,DC=DPUSdemo,DC=local"
Move-ADObject -Identity $User.DistinguishedName -TargetPath $DisabledOU
Write-Host "Moved to Disabled_Accounts OU" -ForegroundColor Yellow

$Date = Get-Date
$LogEntry = "$Date | OFFBOARDED | $FullName | $Title | $Department | Reason: $Reason"
Add-Content -Path "C:\Scripts\access_log.txt" -Value $LogEntry

Write-Host "SUCCESS: $FullName has been offboarded." -ForegroundColor Green
Write-Host "Logged to C:\Scripts\access_log.txt" -ForegroundColor Green