#PowerShell script put together by: Hunter Fennell
#Purpose: Collect crash, RAM, drive and event log info from a Windows 10/11 PC that keeps crashing, saved to one text file on the desktop
#Last Updated: December 23rd 2026

# How to run it: open PowerShell as admin in the folder with this script and run .\Get-CrashDiagnostics.ps1
# If Windows blocks it from running, use Set-ExecutionPolicy -Scope Process Bypass first, that only applies to the open window
# Add -Days 30 to look further back, or -Repair to also run DISM and SFC at the end

# Needs admin or the drive checks, chkdsk and some of the logs will fail
#Requires -RunAsAdministrator

param(
    # 14 days is usually enough to see a pattern without the report getting huge
    [int]$Days = 14,

    # Off by default since DISM and SFC change Windows system files, test the RAM first because repairing files with bad RAM can make things worse
    [switch]$Repair
)

# Ask Windows where the desktop is instead of assuming C:\Users, since OneDrive can move it
$Desktop = [Environment]::GetFolderPath('Desktop')
$Report  = Join-Path $Desktop ("CrashReport_{0:yyyy-MM-dd_HHmm}.txt" -f (Get-Date))
$Since   = (Get-Date).AddDays(-$Days)

# Every check below runs through this so they all get written to the report the same way
# If a check fails or finds nothing it writes that down and moves on, so one bad check doesn't stop the whole script
function Add-Section {
    param([string]$Title, [scriptblock]$Command)

    Write-Host "Checking: $Title"
    "`r`n===== $Title =====" | Out-File $Report -Append -Encoding utf8

    try {
        $ErrorActionPreference = 'Stop'
        $Result = & $Command | Out-String -Width 300
        if ([string]::IsNullOrWhiteSpace($Result)) { $Result = 'Nothing found.' }
    }
    catch {
        $Result = "No result: $($_.Exception.Message)"
    }

    $Result | Out-File $Report -Append -Encoding utf8
}

"Crash report created $(Get-Date)" | Out-File $Report -Encoding utf8

# Exact model so I can find the right BIOS, drivers and RAM for it
# Serial number is left out on purpose so the report is safer to share
Add-Section 'Model' {
    Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model | Format-List
}

# BIOS version to compare against the newest one on the manufacturer's support page
Add-Section 'BIOS version' {
    Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion, ReleaseDate | Format-List
}

# Lists each RAM stick, different part numbers can mean one was added later and they may not play nice together
Add-Section 'RAM sticks' {
    Get-CimInstance Win32_PhysicalMemory |
        Select-Object DeviceLocator, Manufacturer, PartNumber,
            @{n='SizeGB'; e={$_.Capacity / 1GB}}, ConfiguredClockSpeed |
        Format-Table -AutoSize
}

# Quick health check on the drives, Healthy here does not fully clear a drive so check the next section too
Add-Section 'Drive health' {
    Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus | Format-Table -AutoSize
}

# Wear, temperature and read errors, some drives don't report these so blanks are normal
Add-Section 'Drive wear and errors' {
    Get-PhysicalDisk | Get-StorageReliabilityCounter |
        Select-Object DeviceId, Wear, Temperature, ReadErrorsTotal, ReadErrorsUncorrected |
        Format-Table -AutoSize
}

# Checks the file system while Windows is still running so no reboot is needed
# This is not a full bad sector scan, that would be chkdsk /r which does need a reboot
Add-Section 'File system check (chkdsk /scan)' {
    chkdsk C: /scan
}

# Event ID 41 is logged when the PC went down without shutting down properly
# 0x0 means no stop code was saved, so usually a freeze, power loss or someone holding the power button
# A bunch of different stop codes instead of the same one each time can point to bad RAM
Add-Section 'Unclean shutdowns and stop codes' {
    Get-WinEvent -FilterHashtable @{
        LogName      = 'System'
        ProviderName = 'Microsoft-Windows-Kernel-Power'
        Id           = 41
    } | Select-Object TimeCreated, @{n='StopCode'; e={'0x{0:X}' -f $_.Properties[0].Value}} |
        Format-Table -AutoSize
}

# Checks if Windows saved any crash dumps, these can be opened in WinDbg to dig deeper
Add-Section 'Crash dump files' {
    Get-ChildItem C:\Windows\Minidump, C:\Windows\MEMORY.DMP -ErrorAction SilentlyContinue |
        Select-Object LastWriteTime, Length, FullName | Format-Table -AutoSize
}

# Startup Repair log, this file only exists if Startup Repair has run on this PC
Add-Section 'Startup Repair log' {
    Get-Content C:\Windows\System32\LogFiles\Srt\SrtTrail.txt
}

# Hardware and drive events, warnings are included here since drives will often warn before they fail
# WHEA = hardware errors, if it says Component: Memory look at the RAM
# disk, stornvme, storahci, iaStor and Ntfs = drive or file system problems
Add-Section "Hardware and storage events (last $Days days)" {
    Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2,3; StartTime=$Since} |
        Where-Object ProviderName -match 'disk|stornvme|storahci|iaStor|Ntfs|WHEA' |
        Select-Object TimeCreated, Id, ProviderName, Message | Format-List
}

# Every critical and error event, this is the long one but it also catches things like failed Windows updates
Add-Section "Critical and error events (last $Days days)" {
    Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=$Since} |
        Select-Object TimeCreated, Id, ProviderName, Message | Format-List
}

# Only shows something if Windows Memory Diagnostic has been run, MemTest86 results do not show up here
Add-Section 'Windows Memory Diagnostic results' {
    Get-WinEvent -FilterHashtable @{
        LogName      = 'System'
        ProviderName = 'Microsoft-Windows-MemoryDiagnostics-Results'
    } | Select-Object TimeCreated, Message | Format-List
}

# Only runs if -Repair was added when starting the script
if ($Repair) {
    # DISM goes first because it repairs the copy of Windows files that SFC pulls from
    Write-Host 'Running DISM. This can take a while.'
    DISM /Online /Cleanup-Image /RestoreHealth

    # SFC then checks the system files and replaces any damaged ones
    Write-Host 'Running SFC.'
    sfc /scannow
}

# Sleep test, left commented out on purpose and only worth trying if the RAM passes MemTest86
# Turns off hibernation and Fast Startup to see if the crashes are tied to sleep, remove the # to use it
# powercfg /h off

# Run this one to turn them back on after
# powercfg /h on

Write-Host "`nDone. Report saved to: $Report"
