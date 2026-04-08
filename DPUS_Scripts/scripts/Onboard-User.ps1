# ============================================
# DermSecure - Onboard-User.ps1
# Created by: Jacques Ballou
# Description: Automates new user provisioning
# in Active Directory for DPUSdemo.local
# ============================================

param (
    [string]$FirstName,
    [string]$LastName,
    [string]$Department,
    [string]$Title,
    [string]$Location
)

$FullName = "$FirstName $LastName"
$SamAccount = ($FirstName[0] + "." + $LastName).ToLower()
$UPN = "$SamAccount@DPUSdemo.local"
$TempPassword = ConvertTo-SecureString "Welcome@DPUS2024!" -AsPlainText -Force

switch ($Department) {
    "Clinical Staff" {
        $OUPath = "OU=Clinical_Staff,OU=DPUS_Departments,DC=DPUSdemo,DC=local"
        $Group = "GRP_ClinicalStaff"
    }
    "IT" {
        $OUPath = "OU=IT,OU=DPUS_Departments,DC=DPUSdemo,DC=local"
        $Group = "GRP_IT_Admins"
    }
    "Front Desk" {
        $OUPath = "OU=Front_Desk,OU=DPUS_Departments,DC=DPUSdemo,DC=local"
        $Group = "GRP_FrontDesk"
    }
    "Contractors" {
        $OUPath = "OU=Contractors,OU=DPUS_Departments,DC=DPUSdemo,DC=local"
        $Group = "GRP_Contractors"
    }
    default {
        Write-Host "ERROR: Unknown department '$Department'" -ForegroundColor Red
        exit
    }
}

New-ADUser `
    -Name $FullName `
    -GivenName $FirstName `
    -Surname $LastName `
    -SamAccountName $SamAccount `
    -UserPrincipalName $UPN `
    -Path $OUPath `
    -AccountPassword $TempPassword `
    -Enabled $true `
    -Title $Title `
    -Department $Department `
    -ChangePasswordAtLogon $true

Add-ADGroupMember -Identity $Group -Members $SamAccount

$LogEntry = "$(Get-Date) | ONBOARDED | $FullName | $Title | $Department | $Location"
Add-Content -Path "C:\Scripts\access_log.txt" -Value $LogEntry

Write-Host "SUCCESS: $FullName has been onboarded." -ForegroundColor Green
Write-Host "Account: $SamAccount | Group: $Group" -ForegroundColor Green
Write-Host "Logged to C:\Scripts\access_log.txt" -ForegroundColor Green