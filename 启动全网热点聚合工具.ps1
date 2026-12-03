param([switch]$NoPause)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $ProjectRoot

$EnvFile = Join-Path $ProjectRoot '.env'
if (Test-Path -LiteralPath $EnvFile) {
    foreach ($Line in Get-Content -LiteralPath $EnvFile -Encoding UTF8) {
        if ($Line -match '^\s*#' -or $Line -notmatch '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=(.*)$') {
            continue
        }
        $Name = $Matches[1]
        $Value = $Matches[2].Trim()
        if ($Value.Length -ge 2 -and $Value[0] -eq $Value[$Value.Length - 1] -and ($Value[0] -eq '"' -or $Value[0] -eq "'")) {
            $Value = $Value.Substring(1, $Value.Length - 2)
        }
        [Environment]::SetEnvironmentVariable($Name, $Value, 'Process')
    }
}

Write-Host '============================================================' -ForegroundColor Cyan
Write-Host '  全网热点聚合工具（TrendRadar）' -ForegroundColor Cyan
Write-Host '  多平台热点追踪 · RSS 聚合 · AI 分析' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

if ([string]::IsNullOrWhiteSpace($env:AI_API_KEY)) {
    $env:AI_ANALYSIS_ENABLED = 'false'
    $env:AI_TRANSLATION_ENABLED = 'false'
    Write-Host '未配置 AI_API_KEY，本次仅抓取热点；可在安装目录的 .env 中启用 AI 分析。' -ForegroundColor Yellow
} else {
    Write-Host "AI 分析已启用：$env:AI_MODEL" -ForegroundColor Green
}

$Uv = Get-Command uv -ErrorAction SilentlyContinue
if (-not $Uv) {
    Write-Host '未找到 uv，请先安装 uv 后重新打开此程序。' -ForegroundColor Red
    if (-not $NoPause) { Read-Host '按 Enter 关闭' }
    exit 1
}

& $Uv.Source run python -m trendradar
$ExitCode = $LASTEXITCODE
if ($ExitCode -ne 0) {
    Write-Host "运行失败，退出码：$ExitCode" -ForegroundColor Red
} else {
    Write-Host '热点追踪完成，最新报告已在浏览器中打开。' -ForegroundColor Green
}
if (-not $NoPause) { Read-Host '按 Enter 关闭' }
exit $ExitCode
