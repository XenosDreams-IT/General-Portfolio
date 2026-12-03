# Scripts

Scripts I've written for labs, coursework and my homelab. Credentials, hostnames and environment-specific values are removed or replaced with placeholders. Read before running, and test in a lab first.

## PowerShell

| Script | Purpose | Used in |
|---|---|---|
| [PowerShell_Menu_Script.ps1](powershell/PowerShell_Menu_Script.ps1) | Looping admin menu: system info, C: disk space, folder size, copy .txt files, create a local user, start/stop a service, change IP, ping. System info and disk space work locally or remotely. | NAIT Windows client coursework |

## Bash

| Script | Purpose | Used in |
|---|---|---|
| [menu_script](bash/menu_script) | Looping menu: move empty files, check file size, compare which file is newer, check read/write/execute permissions. Counts selections processed. Calls the `move_empty` and `file_size` helper scripts (not included). | NAIT Linux coursework |
