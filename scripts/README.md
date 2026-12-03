# Scripts

Scripts I've written for labs, coursework and my homelab. Credentials, hostnames and environment-specific values are removed or replaced with placeholders. Read before running, and test in a lab first.

## PowerShell

| Script | Purpose | Used in |
|---|---|---|
| [Department_OU_Creation_Script.ps1](powershell/Department_OU_Creation_Script.ps1) | Bulk-creates OUs from a CSV. Skips OUs that already exist and protects new ones from accidental deletion. | NAIT capstone |
| [Employee_User_Creation_Script.ps1](powershell/Employee_User_Creation_Script.ps1) | Bulk-creates AD users from a CSV. Skips users that already exist and forces a password change at first logon. | PowerShell module assignment, reused in the NAIT capstone |
| [PowerShell_Menu_Script.ps1](powershell/PowerShell_Menu_Script.ps1) | Looping admin menu: system info, C: disk space, folder size, copy .txt files, create a local user, start/stop a service, change IP, ping. System info and disk space work locally or remotely. | NAIT Windows client coursework |

## Bash

| Script | Purpose | Used in |
|---|---|---|
| [menu_script](bash/menu_script) | Looping menu: move empty files, check file size, compare which file is newer, check read/write/execute permissions. Counts selections processed. Calls the `move_empty` and `file_size` helper scripts (not included). | NAIT Linux coursework |
