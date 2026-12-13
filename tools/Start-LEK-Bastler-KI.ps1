$ErrorActionPreference = 'Stop'
$rootDirectory = $PSScriptRoot
$ollamaDirectory = Join-Path $rootDirectory 'ollama'
$ollamaExecutable = Join-Path $ollamaDirectory 'ollama.exe'
$modelDirectory = Join-Path $rootDirectory 'ollama-models'
$ollamaHost = '127.0.0.1:11435'
$modelName = 'qwen3:4b'
$baseUrl = "http://$ollamaHost"
$serverLog = Join-Path $rootDirectory 'ollama-stderr.log'
$serverOutputLog = Join-Path $rootDirectory 'ollama-stdout.log'
$serverProcess = $null

function Get-OllamaTags {
    try {
        return Invoke-RestMethod -Uri "$baseUrl/api/tags" -TimeoutSec 2
    } catch {
        return $null
    }
}

function Wait-ForOllama {
    param([System.Diagnostics.Process]$Process)

    $deadline = [DateTime]::UtcNow.AddSeconds(90)
    while ([DateTime]::UtcNow -lt $deadline) {
        if ($Process.HasExited) {
            throw "Ollama wurde unerwartet beendet. Protokoll: $serverLog"
        }
        $tags = Get-OllamaTags
        if ($null -ne $tags) {
            return $tags
        }
        Start-Sleep -Seconds 1
    }
    throw "Ollama wurde nicht rechtzeitig bereit. Protokoll: $serverLog"
}

try {
    if (-not (Test-Path $ollamaExecutable) -or -not (Test-Path $modelDirectory)) {
        throw 'Die lokale Ollama-Installation ist unvollständig. Führen Sie das KI-Setup erneut aus.'
    }

    $env:OLLAMA_MODELS = $modelDirectory
    $env:OLLAMA_HOST = $ollamaHost
    $env:LEK_BASTLER_OLLAMA_HOST = "http://$ollamaHost"
    $env:LEK_BASTLER_OLLAMA_MODEL = $modelName

    $tags = Get-OllamaTags
    if ($null -eq $tags) {
        $serverProcess = Start-Process `
            -FilePath $ollamaExecutable `
            -ArgumentList 'serve' `
            -WorkingDirectory $ollamaDirectory `
            -WindowStyle Hidden `
            -PassThru `
            -RedirectStandardOutput $serverOutputLog `
            -RedirectStandardError $serverLog
        $tags = Wait-ForOllama -Process $serverProcess
    }

    if (-not ($tags.models | Where-Object { $_.name -eq $modelName })) {
        throw "Das Modell $modelName ist am lokalen Ollama-Dienst nicht verfügbar."
    }

    $application = Get-ChildItem -LiteralPath $rootDirectory -Filter 'LEK-Bastler_*.exe' -File |
        Select-Object -First 1
    if ($null -eq $application) {
        throw 'Die LEK-Bastler-Anwendung wurde im Installationsordner nicht gefunden.'
    }

    $applicationProcess = Start-Process `
        -FilePath $application.FullName `
        -WorkingDirectory $rootDirectory `
        -PassThru
    $applicationProcess.WaitForExit()
} catch {
    Write-Host "LEK-Bastler mit KI konnte nicht gestartet werden: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host 'Enter zum Schließen'
    exit 1
} finally {
    if ($null -ne $serverProcess -and -not $serverProcess.HasExited) {
        Stop-Process -Id $serverProcess.Id -Force
        Wait-Process -Id $serverProcess.Id -Timeout 10 -ErrorAction SilentlyContinue
    }
}
