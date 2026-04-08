**Author:** Jacques Ballou  
**Date:** April 2026  
**Environment:** Windows Server 2022 Core | Active Directory Domain Services  
**Domain:** DPUSdemo.local  

---

## Project Overview

This lab simulates an enterprise-grade Active Directory environment 
modeled after a multi-location healthcare organization, US Dermatology 
Partners (DPUS) with some of my favorite fictional charactes as employees.
The project demonstrates real-world access control 
analyst responsibilities including identity lifecycle management, 
role-based access control, audit logging, and incident response.

---

## Business Scenario

DermSecure manages identity and access for a dermatology network spanning 
multiple clinic locations across Texas. The environment includes clinical 
staff, IT personnel, front desk coordinators, and contractors; each 
requiring different levels of access to sensitive systems and patient data.

---

## What Was Built

### 1. Domain & Organizational Structure
- Deployed Windows Server 2022 Core and promoted to Domain Controller
- Created domain: `DPUSdemo.local`
- Built OU hierarchy organized by both location and department:
  - Clinics: Houston, Dallas, Austin
  - Departments: Clinical Staff, IT, Front Desk, Contractors
  - Disabled Accounts: holding OU for offboarded users

### 2. Role-Based Access Control (RBAC)
Created security groups mapped to job functions:

| Group | Role | Access Level |
|---|---|---|
| GRP_ClinicalStaff | Dermatologists, MAs | Patient records (Read) |
| GRP_IT_Admins | IT Staff | Full system access |
| GRP_FrontDesk | Front Desk Staff | Scheduling (Read/Write) |
| GRP_Contractors | Contractors | Limited common areas only |
| GRP_Managers | Managers | All departments (Read) |

Users inherit permissions through group membership only — 
no direct permission assignments. This enforces least privilege 
across the organization.

### 3. User Provisioning
Created 8 user accounts across all departments with realistic 
titles, departments, and OU placement:

| User | Title | Department |
|---|---|---|
| Bucky Barnes | Dermatologist | Clinical Staff |
| Edgar Markov | Medical Assistant | Clinical Staff |
| Jacques Ballou | Access Control Analyst | IT |
| Peter Parker | IT Help Desk | IT |
| Hana Song | Front Desk Coordinator | Front Desk |
| Lena Oxton | Patient Services Rep | Front Desk |
| Walter White | Contractor | Contractors |
| Steven Strange | Contractor | Contractors |

### 4. Automated Onboarding & Offboarding
Built two PowerShell scripts to automate the user lifecycle:

**Onboard-User.ps1**
- Creates AD user account with correct attributes
- Places user in appropriate OU based on department
- Assigns user to correct security group
- Forces password change at first logon
- Logs action to access_log.txt with timestamp

**Offboard-User.ps1**
- Removes user from all security groups
- Disables the account
- Moves account to Disabled_Accounts OU
- Logs action to access_log.txt with reason

Example usage:
```powershell
# Onboard a new employee
.\Onboard-User.ps1 -FirstName "Tony" -LastName "Stark" -Department "IT" -Title "Security Engineer" -Location "Dallas"

# Offboard a departing employee  
.\Offboard-User.ps1 -SamAccountName "w.white" -Reason "Contract ended"
```

### 5. Audit Logging & Incident Response
Configured Windows audit policy to capture:
- Logon success and failure events
- Credential validation attempts
- User and computer account management changes

**Simulated Incident:** Detected multiple failed logon attempts 
(Event ID 4625) against account h.song,  consistent with a brute 
force attack. Investigated, documented, and wrote a full incident 
report. See `/docs/Incident-Report.md` for full details.

---

## Skills Demonstrated

- Active Directory administration
- PowerShell scripting and automation
- Role-based access control (RBAC)
- User lifecycle management (provisioning/deprovisioning)
- Least privilege enforcement
- Audit policy configuration
- Security event log analysis
- Incident detection and documentation
- HIPAA-aligned access control practices

---

## Files
