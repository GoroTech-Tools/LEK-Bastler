$ErrorActionPreference = 'Stop'
$appVersion = '__APP_VERSION__'
$ollamaVersion = '0.40.22'
$ollamaUrl = "https://github.com/ollama/ollama/releases/download/v$ollamaVersion/ollama-windows-amd64.zip"
$ollamaSha256 = '8c07d3b7cdc20d8d5a5e129b44f2001e1bd55a06623c448ddcfa91673103f0a8'
$modelName = 'qwen3:4b'
$ollamaHost = '127.0.0.1:11435'

function Wait-ForOllama {
    param(
        [string]$BaseUrl,
        [System.Diagnostics.Process]$ServerProcess
    )

    $deadline = [DateTime]::UtcNow.AddSeconds(90)
    while ([DateTime]::UtcNow -lt $deadline) {
        if ($ServerProcess.HasExited) {
            throw "Ollama wurde unerwartet beendet. Protokoll: $serverLog"
        }
        try {
            return Invoke-RestMethod -Uri "$BaseUrl/api/tags" -TimeoutSec 2
        } catch {
            Start-Sleep -Seconds 1
        }
    }
    throw "Ollama wurde nicht rechtzeitig bereit. Protokoll: $serverLog"
}

$defaultInstallPath = Join-Path $env:LOCALAPPDATA 'Programs\LEK-Bastler-KI'
Write-Host 'LEK-Bastler mit lokalem KI-Modell wird eingerichtet.' -ForegroundColor Cyan
Write-Host "Zielordner [$defaultInstallPath]"
$installInput = Read-Host 'Installationsordner (Enter für Standard)'
if ([string]::IsNullOrWhiteSpace($installInput)) {
    $installPath = $defaultInstallPath
} else {
    $installPath = [System.IO.Path]::GetFullPath($installInput.Trim('"'))
}

if (Test-Path $installPath) {
    throw "Der Zielordner existiert bereits. Wählen Sie einen neuen Ordner: $installPath"
}

$parentPath = Split-Path -Parent $installPath
New-Item -ItemType Directory -Path $parentPath -Force | Out-Null
$stagingPath = Join-Path $parentPath ('.LEK-Bastler-KI-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stagingPath | Out-Null
$completed = $false

try {
    $setupOnlyFiles = @(
        'Install-LEK-Bastler-KI.ps1',
        'Install-LEK-Bastler-KI.cmd',
        'KI-SETUP-README.txt'
    )
    Get-ChildItem -LiteralPath $PSScriptRoot -Force |
        Where-Object { $_.Name -notin $setupOnlyFiles } |
        ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $stagingPath -Recurse -Force
        }

    $applicationExecutable = Join-Path $stagingPath "LEK-Bastler_$appVersion.exe"
    if (-not (Test-Path $applicationExecutable)) {
        throw "Die Anwendung LEK-Bastler v$appVersion fehlt im Setup-Paket."
    }

    $ollamaZip = Join-Path $stagingPath 'ollama-windows-amd64.zip'

    Write-Host "Lade Ollama v$ollamaVersion herunter..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $ollamaUrl -OutFile $ollamaZip -UseBasicParsing
    $actualSha256 = (Get-FileHash -LiteralPath $ollamaZip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualSha256 -ne $ollamaSha256) {
        throw 'Die Prüfsumme des Ollama-Downloads stimmt nicht. Die Installation wurde abgebrochen.'
    }

    $ollamaDirectory = Join-Path $stagingPath 'ollama'
    New-Item -ItemType Directory -Path $ollamaDirectory | Out-Null
    Expand-Archive -LiteralPath $ollamaZip -DestinationPath $ollamaDirectory
    $ollamaExecutable = Join-Path $ollamaDirectory 'ollama.exe'
    if (-not (Test-Path $ollamaExecutable)) {
        throw 'ollama.exe fehlt im heruntergeladenen Windows-Paket.'
    }

    Remove-Item -LiteralPath $ollamaZip -Force
    $modelDirectory = Join-Path $stagingPath 'ollama-models'
    New-Item -ItemType Directory -Path $modelDirectory | Out-Null
    $env:OLLAMA_MODELS = $modelDirectory
    $env:OLLAMA_HOST = $ollamaHost
    $serverLog = Join-Path $stagingPath 'ollama-setup-stderr.log'
    $serverOutputLog = Join-Path $stagingPath 'ollama-setup-stdout.log'

    try {
        Invoke-RestMethod -Uri "http://$ollamaHost/api/tags" -TimeoutSec 2 | Out-Null
        throw "Port $ollamaHost wird bereits verwendet. Schließen Sie den dort laufenden Ollama-Dienst und starten Sie das Setup erneut."
    } catch {
        if ($_.Exception.Message -like 'Port * wird bereits verwendet*') {
            throw
        }
    }

    Write-Host "Lade das Modell $modelName herunter (mehrere GB)..." -ForegroundColor Yellow
    $serverProcess = Start-Process `
        -FilePath $ollamaExecutable `
        -ArgumentList 'serve' `
        -WorkingDirectory $ollamaDirectory `
        -WindowStyle Hidden `
        -PassThru `
        -RedirectStandardOutput $serverOutputLog `
        -RedirectStandardError $serverLog
    try {
        Wait-ForOllama -BaseUrl "http://$ollamaHost" -ServerProcess $serverProcess | Out-Null
        & $ollamaExecutable pull $modelName
        if ($LASTEXITCODE -ne 0) {
            throw "Der Download des Modells $modelName ist fehlgeschlagen."
        }
        $installedModels = Invoke-RestMethod -Uri "http://$ollamaHost/api/tags" -TimeoutSec 10
        if (-not ($installedModels.models | Where-Object { $_.name -eq $modelName })) {
            throw "Ollama meldet das erwartete Modell $modelName nach dem Download nicht."
        }
    } finally {
        if (-not $serverProcess.HasExited) {
            Stop-Process -Id $serverProcess.Id -Force
            Wait-Process -Id $serverProcess.Id -Timeout 10 -ErrorAction SilentlyContinue
        }
    }

    @(
        'KI-Modell: Qwen3 4B',
        'Modelllizenz: Apache License 2.0',
        'https://github.com/QwenLM/Qwen3',
        '',
        'Ollama wird bei der Ersteinrichtung von https://github.com/ollama/ollama geladen.',
        'Die KI-Verarbeitung erfolgt lokal auf diesem Computer.'
    ) | Set-Content -LiteralPath (Join-Path $stagingPath 'KI-MODELL-LIZENZ.txt') -Encoding UTF8

    Move-Item -LiteralPath $stagingPath -Destination $installPath
    $completed = $true

    $desktopPath = [Environment]::GetFolderPath('Desktop')
    $shortcutPath = Join-Path $desktopPath 'LEK-Bastler mit KI.lnk'
    try {
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = Join-Path $installPath 'Start-LEK-Bastler-KI.cmd'
        $shortcut.WorkingDirectory = $installPath
        $shortcut.Description = 'LEK-Bastler mit lokalem KI-Modell starten'
        $shortcut.Save()
    } catch {
        Write-Warning "Die Desktop-Verknüpfung konnte nicht angelegt werden. Starten Sie stattdessen: $installPath\Start-LEK-Bastler-KI.cmd"
    }

    Write-Host "`nEinrichtung abgeschlossen." -ForegroundColor Green
    Write-Host "Installationsordner: $installPath"
    Write-Host 'Starten Sie LEK-Bastler über die Desktop-Verknüpfung „LEK-Bastler mit KI“.'
    Read-Host 'Enter zum Schließen'
} finally {
    if (-not $completed -and (Test-Path $stagingPath)) {
        Remove-Item -LiteralPath $stagingPath -Recurse -Force
    }
}
