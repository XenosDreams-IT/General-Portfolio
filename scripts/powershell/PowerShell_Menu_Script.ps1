#PowerShell script created by: Hunter Fennell
#Purpose: Windows 10 client admin menu assignment, options 1 and 2 can run on the local machine or a remote machine

# Draws the main menu every time the loop comes back around so the user always sees their options
function Show-Menu {
    Write-Host "`n" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "=                Main Menu                 =" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "`nSelect an option:"
    Write-Host "1. Display system information"
    Write-Host "2. Display disk space used/free (C: drive)"
    Write-Host "3. Display folder disk usage"
    Write-Host "4. Copy .txt files from a source folder"
    Write-Host "5. Create a local user"
    Write-Host "6. Start/Stop a service"
    Write-Host "7. Change local IP address"
    Write-Host "8. Ping an IP address/hostname"
    Write-Host "9. Exit"
}

# Keeps asking until the user types local or remote, anything else just asks again instead of breaking the option they picked
function Validate-RemoteOrLocal {
    param([string]$Selection)
    while ($Selection -notin @("local", "remote")) {
        $Selection = Read-Host "Is this operation for 'local' or 'remote'?"
    }
    return $Selection
}

# Option 1, Get-ComputerInfo locally, or the same command sent to the remote machine with Invoke-Command
function Display-SystemInfo {
    param([string]$Target)
    if ($Target -eq "local") {
        Get-ComputerInfo
    } else {
        $RemoteComputer = Read-Host "Enter remote computer name"
        Invoke-Command -ComputerName $RemoteComputer -ScriptBlock { Get-ComputerInfo }
    }
}

# Option 2, only checks the C: drive since the assignment allowed assuming C: only
function Display-DiskSpace {
    param([string]$Target)
    if ($Target -eq "local") {
        Get-PSDrive -Name C | Select-Object Used, Free
    } else {
        $RemoteComputer = Read-Host "Enter remote computer name"
        Invoke-Command -ComputerName $RemoteComputer -ScriptBlock { Get-PSDrive -Name C | Select-Object Used, Free }
    }
}

# Option 3, adds up the size of every file in the folder and its subfolders and shows it in MB so it's readable
function Display-FolderUsage {
    $FolderPath = Read-Host "Enter the folder path"
    if (Test-Path $FolderPath) {
        $Size = Get-ChildItem $FolderPath -Recurse | Measure-Object -Property Length -Sum
        Write-Host "The folder size is $($Size.Sum/1MB) MB."
    } else {
        Write-Host "Invalid folder path. Please try again."
    }
}

# Option 4, only grabs .txt files from the source folder and copies them over one at a time
function Copy-TextFiles {
    $Source = Read-Host "Enter source folder path"
    $Destination = Read-Host "Enter destination folder path"
    if (Test-Path $Source) {
        Get-ChildItem $Source -Filter "*.txt" | ForEach-Object {
            Copy-Item $_.FullName -Destination $Destination
        }
        Write-Host "Text files copied successfully."
    } else {
        Write-Host "Invalid source path. Please try again."
    }
}

# Option 5, password is read as a SecureString so it never shows on screen while typing
function Create-LocalUser {
    $UserName = Read-Host "Enter the username"
    $Password = Read-Host "Enter the password" -AsSecureString
    New-LocalUser -Name $UserName -Password $Password -FullName $UserName -Description "Created via script"
    Write-Host "User created successfully."
}

# Option 6, start or stop a service by name, anything other than start or stop gets rejected
function Manage-Service {
    $ServiceName = Read-Host "Enter the service name"
    $Action = Read-Host "Do you want to start or stop the service? (start/stop)"
    if ($Action -eq "start") {
        Start-Service $ServiceName
        Write-Host "Service started successfully."
    } elseif ($Action -eq "stop") {
        Stop-Service $ServiceName
        Write-Host "Service stopped successfully."
    } else {
        Write-Host "Invalid action. Please try again."
    }
}

# Option 7, sets a new static IP, gateway and DNS on the interface index the user gives
# Run Get-NetAdapter first to find the right interface index
function Change-IPAddress {
    $InterfaceIndex = Read-Host "Enter the network interface index"
    $IPAddress = Read-Host "Enter new IP address"
    # -PrefixLength takes CIDR notation (e.g. 24), not a dotted subnet mask (e.g. 255.255.255.0)
    $SubnetMask = Read-Host "Enter new prefix length (e.g. 24 for 255.255.255.0)"
    $Gateway = Read-Host "Enter new gateway"
    $DNS = Read-Host "Enter new DNS server address"
    New-NetIPAddress -InterfaceIndex $InterfaceIndex -IPAddress $IPAddress -PrefixLength $SubnetMask -DefaultGateway $Gateway
    Set-DnsClientServerAddress -InterfaceIndex $InterfaceIndex -ServerAddresses $DNS
    Write-Host "IP address updated successfully."
}

# Option 8, sends one ping and just returns TRUE or FALSE so the result is easy to read
function Test-Ping {
    # $Host is a reserved, read-only PowerShell variable, so the target uses its own name
    $PingTarget = Read-Host "Enter IP address or hostname"
    if (Test-Connection -ComputerName $PingTarget -Count 1 -Quiet) {
        Write-Host "TRUE"
    } else {
        Write-Host "FALSE"
    }
}

# Main loop, keeps showing the menu until the user enters 9
$Exit = $false
while (-not $Exit) {
    Show-Menu
    $Choice = Read-Host "Enter your choice (1-9)"
    switch ($Choice) {
        1 {
            $Target = Validate-RemoteOrLocal ""
            Display-SystemInfo -Target $Target
        }
        2 {
            $Target = Validate-RemoteOrLocal ""
            Display-DiskSpace -Target $Target
        }
        3 {
            Display-FolderUsage
        }
        4 {
            Copy-TextFiles
        }
        5 {
            Create-LocalUser
        }
        6 {
            Manage-Service
        }
        7 {
            Change-IPAddress
        }
        8 {
            Test-Ping
        }
        9 {
            # Flipping $Exit to true ends the while loop and closes the menu
            $Exit = $true
            Write-Host "Exiting..."
        }
        # Anything that isn't 1 through 9 lands here and the menu shows again
        Default {
            Write-Host "Invalid selection. Please try again."
        }
    }
}
