param(
    [switch]$PythonOnly,
    [switch]$OllamaOnly
)

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 may otherwise negotiate an older TLS version.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallerDir = Join-Path $Root 'Installers'
New-Item -ItemType Directory -Force -Path $InstallerDir | Out-Null

$PythonUrl = 'https://www.python.org/ftp/python/3.13.17/python-3.13.17-amd64.exe'
$OllamaUrl = 'https://ollama.com/download/OllamaSetup.exe'
$PythonFile = Join-Path $InstallerDir 'python-3.13.17-amd64.exe'
$OllamaFile = Join-Path $InstallerDir 'OllamaSetup.exe'

function Test-PythonExe([string]$Exe) {
    if ([string]::IsNullOrWhiteSpace($Exe) -or !(Test-Path $Exe)) { return $false }
    $probe = "import sys,struct; print('PY_OK' if sys.version_info >= (3,10) and struct.calcsize('P')*8 == 64 else 'PY_NO')"
    try {
        $out = (& $Exe -c $probe 2>$null | Out-String).Trim()
        return ($LASTEXITCODE -eq 0 -and $out -eq 'PY_OK')
    } catch { return $false }
}

function Test-PythonRuntime {
    try {
        $cmd = Get-Command python -ErrorAction Stop
        if (Test-PythonExe $cmd.Source) { return $true }
    } catch { }
    try {
        $cmd = Get-Command py -ErrorAction Stop
        $probe = "import sys,struct; print('PY_OK' if sys.version_info >= (3,10) and struct.calcsize('P')*8 == 64 else 'PY_NO')"
        $out = (& $cmd.Source -3 -c $probe 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $out -eq 'PY_OK') { return $true }
    } catch { }
    # The current PowerShell process may not inherit the PATH update made by
    # the just-finished per-user Python installer. Check its default install path.
    $known = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python313\python.exe'
    return (Test-PythonExe $known)
}

function Test-OllamaRuntime {
    try {
        $cmd = Get-Command ollama -ErrorAction Stop
        if ($cmd) { return $true }
    } catch { }
    $known = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'
    return (Test-Path $known)
}

function Get-Installer([string]$Url, [string]$Destination, [long]$MinimumBytes) {
    if (Test-Path $Destination) {
        $existing = Get-Item $Destination
        if ($existing.Length -ge $MinimumBytes) { return $Destination }
        Remove-Item -Force $Destination
    }
    Write-Host "Downloading official installer:" -ForegroundColor Cyan
    Write-Host "  $Url"
    try {
        Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing
    } catch {
        throw "Download failed. Check your internet connection and download the installer from its official website. Details: $($_.Exception.Message)"
    }
    if (!(Test-Path $Destination) -or (Get-Item $Destination).Length -lt $MinimumBytes) {
        Remove-Item -Force $Destination -ErrorAction SilentlyContinue
        throw 'The downloaded file was incomplete or unexpectedly small. It has been removed.'
    }
    return $Destination
}

function Install-PythonIfMissing {
    if (Test-PythonRuntime) {
        Write-Host 'Suitable 64-bit Python 3.10+ is already installed.' -ForegroundColor Green
        return $true
    }
    Write-Host 'A suitable 64-bit Python 3.10+ installation was not found.' -ForegroundColor Yellow
    $answer = Read-Host 'Install the verified Python 3.13.17 x64 runtime for this Windows user? (Y/N)'
    if ($answer -notmatch '^(Y|YES)$') {
        Write-Host 'Python setup skipped. py cannot be installed until a suitable Python runtime is available.' -ForegroundColor Yellow
        return $false
    }
    $file = Get-Installer $PythonUrl $PythonFile 10000000
    Write-Host 'Installing Python for the current user. No third-party Python packages are installed by this step.' -ForegroundColor Cyan
    $args = @('/quiet','InstallAllUsers=0','PrependPath=1','Include_launcher=1','Include_pip=0','Include_test=0')
    $proc = Start-Process -FilePath $file -ArgumentList $args -Wait -PassThru
    if ($proc.ExitCode -notin @(0,3010)) {
        throw "Python installer returned exit code $($proc.ExitCode)."
    }
    if (!(Test-PythonRuntime)) {
        throw 'Python installation finished, but a suitable runtime was not detected. Sign out and back in, or repair Python, then retry.'
    }
    Write-Host 'Python runtime is ready.' -ForegroundColor Green
    return $true
}

function Install-OllamaIfMissing {
    if (Test-OllamaRuntime) {
        Write-Host 'Ollama is already installed.' -ForegroundColor Green
        return $true
    }
    Write-Host 'Ollama is optional. It enables local-model mode when a compatible local model is configured.' -ForegroundColor Yellow
    $answer = Read-Host 'Download and open the official Ollama for Windows installer now? (Y/N)'
    if ($answer -notmatch '^(Y|YES)$') {
        Write-Host 'Ollama setup skipped. py can still use configured cloud providers.' -ForegroundColor Yellow
        return $false
    }
    $file = Get-Installer $OllamaUrl $OllamaFile 20000000
    Write-Host 'Opening the official Ollama installer. Follow its on-screen instructions.' -ForegroundColor Cyan
    $proc = Start-Process -FilePath $file -Wait -PassThru
    if ($proc.ExitCode -ne 0) {
        Write-Host "Ollama installer returned exit code $($proc.ExitCode)." -ForegroundColor Yellow
    }
    if (Test-OllamaRuntime) {
        Write-Host 'Ollama is ready.' -ForegroundColor Green
        return $true
    }
    Write-Host 'Ollama was not detected in this session. Finish setup if its window is still open, then run Install_Ollama_if_missing.bat again.' -ForegroundColor Yellow
    return $false
}

Write-Host ''
Write-Host 'py prerequisite setup' -ForegroundColor Cyan
Write-Host '---------------------'

$pythonOK = $true
$ollamaOK = $true
if (!$OllamaOnly) { $pythonOK = Install-PythonIfMissing }
if (!$PythonOnly) { $ollamaOK = Install-OllamaIfMissing }

Write-Host ''
if (!$pythonOK) {
    Write-Host 'A suitable Python runtime is required before the py installer can continue.' -ForegroundColor Red
    exit 2
}
if ($ollamaOK) {
    Write-Host 'Prerequisite checks finished. Continue with Install py.bat.' -ForegroundColor Green
} else {
    Write-Host 'Python is ready. Ollama was skipped or is not yet detected; local-model mode may be unavailable.' -ForegroundColor Yellow
    Write-Host 'You may continue with the py installer if you do not need local-model mode yet.'
}
exit 0
