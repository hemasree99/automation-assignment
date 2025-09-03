# monitor.ps1 - Cross-platform CPU & Memory monitoring

# --- Config ---
$cpuThreshold = if ($env:CPU_THRESHOLD) { $env:CPU_THRESHOLD } else { 80 }
$memThreshold = if ($env:MEM_THRESHOLD) { $env:MEM_THRESHOLD } else { 75 }

# Log directory (cross-platform)
$logDir = Join-Path $HOME "Logs"
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir | Out-Null
}
$logFile = Join-Path $logDir "monitor.log"

# --- Collect CPU and Memory ---
$cpuLoad = 0
$usedMemPct = 0

if ($IsWindows) {
    # Windows methods
    $cpuLoad = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
    $os = Get-CimInstance Win32_OperatingSystem
    $totalMem = $os.TotalVisibleMemorySize
    $freeMem  = $os.FreePhysicalMemory
    $usedMemPct = [math]::Round((($totalMem - $freeMem) / $totalMem) * 100, 2)
}
else {
    # macOS / Linux methods
    try {
        # CPU load average (1 minute)
        $cpuLoad = (uptime | awk '{print $(NF-2)}').Trim(",")
        $cpuLoad = [math]::Round([double]$cpuLoad * 100 / [Environment]::ProcessorCount, 2)

        # Memory usage
        if ($IsMacOS) {
            $memStats = vm_stat
            $pageSize = 4096
            $pagesFree = ($memStats | Where-Object {$_ -match "Pages free"}).Split(":")[1].Trim() -as [int]
            $pagesActive = ($memStats | Where-Object {$_ -match "Pages active"}).Split(":")[1].Trim() -as [int]
            $pagesInactive = ($memStats | Where-Object {$_ -match "Pages inactive"}).Split(":")[1].Trim() -as [int]
            $pagesWired = ($memStats | Where-Object {$_ -match "Pages wired down"}).Split(":")[1].Trim() -as [int]
            $totalMem = ($pagesFree + $pagesActive + $pagesInactive + $pagesWired) * $pageSize
            $usedMem = ($pagesActive + $pagesWired) * $pageSize
            $usedMemPct = [math]::Round(($usedMem / $totalMem) * 100, 2)
        }
        else {
            # Linux
            $memInfo = Get-Content /proc/meminfo
            $totalMem = ($memInfo | Where-Object {$_ -match "^MemTotal"}).Split()[1] -as [double]
            $freeMem  = ($memInfo | Where-Object {$_ -match "^MemAvailable"}).Split()[1] -as [double]
            $usedMemPct = [math]::Round((($totalMem - $freeMem) / $totalMem) * 100, 2)
        }
    }
    catch {
        $cpuLoad = 0
        $usedMemPct = 0
    }
}

# --- Log Entry ---
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$logEntry = "$timestamp - CPU: $cpuLoad%, Memory: $usedMemPct%"

Add-Content -Path $logFile -Value $logEntry
Write-Output $logEntry

# --- Alerts (optional) ---
if ($cpuLoad -gt $cpuThreshold -or $usedMemPct -gt $memThreshold) {
    Write-Warning "Threshold exceeded! (CPU: $cpuLoad%, Memory: $usedMemPct%)"
    # Add Send-MailMessage here if you want email alerts
}
