#=============================================
# Project: Computer Troubleshooting & Inventory
# Purpose: Generate a basic Windows system report
#=============================================

$ProjectPath = "C:\IT-Cybersecurity-Portfolio\01-Computer-Troubleshooting"

#create reports directory
$ReportPath = Join-Path $projectPath "reports"

New-Item -ItemType Directory -Path $ReportPath -Force |
    Out-Null

# Collect Windows information
$OS = Get-CimInstance Win32_OperatingSystem
$Computer = Get-CimInstance Win32_ComputerSystem
$Processor = Get-CimInstance Win32_Processor

# Calculate installed RAM
$RAMBytes = (Get-CimInstance Win32_PhysicalMemory |
    Measure-Object -Property Capacity -Sum).Sum 

$RAMGB = [math]::Round($RAMBytes / 1GB, 2)

# Collect disk information
$Disks = Get-CimInstance Win32_DiskDrive |
    Select-Object Model,
        @{Name="SizeGB";Expression={
            [math]::Round($_.Size / 1GB, 2)
        }}

# Collect Storage volume information
$Volumes = Get-Volume |
    Where-Object {$_.DriveLetter} |
    Select-Object DriveLetter, FileSystem,
        @{Name="SizeGB";Expression={
            [math]::Round($_.Size / 1GB, 2)
        }},
        @{Name="FreeSpaceGB";Expression={
            [math]::Round($_.SizeRemaining / 1GB, 2)
        }}

# Build  the report
$Report = @()

$Report += "COMPUTER SYSTEM INVENTORY"
$Report += "Generated: $(Get-Date)"
$Report += "==================================="
$Report += ""
$Report += "OPERATING SYSTEM"
$Report += "OS: $($OS.Caption)"
$Report += "Version: $($OS.Version)"
$Report += "Build: $($OS.BuildNumber)"
$Report += ""
$Report += "COMPUTER HARDWARE"
$Report += "Manufacturer: $($Computer.Manufacturer)"
$Report += "Model: $($Computer.Model)"
$Report += "Processor: $($Processor.Name)"
$Report += "RAM: $RAMGB GB"
$Report += ""
$Report += "PHYSICAL DISKS"

foreach ($Disk in $Disks) {
    $Report += "Disk: $($Disk.Model)"
    $Report += "Capacity: $($Disk.SizeGB) GB"
}

$Report += ""
$Report += "STORAGE VOLUMES"

foreach ($Volume in $Volumes) {
    $Report += "Drive: $($Volume.DriveLetter)"
    $Report += "File System: $($Volume.FileSystem)"
    $Report += "Capacity: $($Volume.SizeGB) GB"
    $Report += "Free Space: $($Volume.FreeSpaceGB) GB"
    $Report += ""
}

# Export report
$OutputFile = Join-Path $ReportPath "SystemInventoryReport.txt"

$Report | Out-File -FilePath $OutputFile -Encoding utf8

Write-Host "System inventory completed!" -ForegroundColor Green
Write-Host "Report saved to: $OutputFile"