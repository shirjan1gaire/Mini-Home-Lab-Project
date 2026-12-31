# Windows PowerShell 5.1. Run with -Install once to schedule the daily pull.
param([switch]$Install)
$ErrorActionPreference = 'Stop'
$task = 'HomeLab Website Backup'
$folder = Join-Path $HOME 'HomeLab-Backups'
# Replace these two values with your Ubuntu login and backup folder.
$server = 'student@lab-server'
$remote = '/home/student/homelab/backups'
$log = Join-Path $folder 'transfer.log'
$bin = "$env:SystemRoot\System32\OpenSSH"
$options = @('-o','BatchMode=yes','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=10')
New-Item -ItemType Directory -Path $folder -Force | Out-Null

if ($Install) {
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    $action = New-ScheduledTaskAction -Execute "$PSHOME\powershell.exe" -Argument (
        '-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "{0}"' -f $PSCommandPath
    )
    $trigger = New-ScheduledTaskTrigger -Daily -At '8:30 PM'
    $optionsForTask = @{
        StartWhenAvailable = $true
        AllowStartIfOnBatteries = $true
        DontStopIfGoingOnBatteries = $true
        MultipleInstances = 'IgnoreNew'
        RestartCount = 3
        RestartInterval = New-TimeSpan -Minutes 15
        ExecutionTimeLimit = New-TimeSpan -Minutes 10
    }
    $settings = New-ScheduledTaskSettingsSet @optionsForTask
    $job = @{
        TaskName = $task
        Action = $action
        Trigger = $trigger
        Principal = $principal
        Settings = $settings
    }
    Register-ScheduledTask @job | Out-Null
    Start-ScheduledTask -TaskName $task
    Write-Output "Registered $task and started a test run."
    return
}

function Write-TransferLog($message) {
    Add-Content -LiteralPath $log -Value "$(Get-Date -Format s) $message"
}

$temp = $null
try {
    # Check every available backup in case the laptop missed a day.
    $rows = & "$bin\ssh.exe" @options $server "cd '$remote' && sha256sum website_*.tar.gz"
    if ($LASTEXITCODE -ne 0 -or !$rows) { throw 'Unable to read the Ubuntu backup list.' }
    $copied = 0
    $verified = 0
    $latest = [datetime]::MinValue
    foreach ($row in $rows) {
        if ($row -notmatch '^([0-9a-f]{64})  (website_([0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2})\.tar\.gz)$') {
            throw 'Unexpected archive name or checksum.'
        }
        $hash = $Matches[1]
        $name = $Matches[2]
        $stamp = [datetime]::ParseExact($Matches[3], 'yyyy-MM-dd_HH-mm-ss', [cultureinfo]::InvariantCulture)
        if ($stamp -gt $latest) { $latest = $stamp }
        $file = Join-Path $folder $name
        if (Test-Path -LiteralPath $file) {
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $hash) {
                throw "Checksum mismatch for $name. Existing copy preserved."
            }
        } else {
            # Only give the download its final name after verification.
            $temp = Join-Path $folder "$([guid]::NewGuid()).part"
            & "$bin\scp.exe" @options "${server}:$remote/$name" $temp
            if ($LASTEXITCODE -ne 0) { throw "Transfer failed for $name" }
            if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -ne $hash) {
                throw "Download checksum mismatch for $name"
            }
            [IO.File]::Move($temp, $file)
            $temp = $null
            $copied++
        }
        $verified++
    }
    if ($latest -lt [datetime]::UtcNow.AddHours(-26)) { throw 'Latest Ubuntu backup is over 26 hours old.' }
    Write-TransferLog "SUCCESS | Copied $copied | SHA-256 verified $verified | Latest UTC $($latest.ToString('s'))"
} catch {
    Write-TransferLog "FAILED | $($_.Exception.Message)"
    exit 1
} finally {
    if ($temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
}
