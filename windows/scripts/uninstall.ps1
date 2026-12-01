# Resolume Arena 6 简体中文汉化 —— Windows 恢复英文

param(
    [string]$AppDir = "",
    [switch]$Quiet
)

$ErrorActionPreference = "Stop"

$Pkg = Split-Path -Parent $PSScriptRoot
$Bak = Join-Path $env:LOCALAPPDATA "ResolumeZh\backup"

function Test-ResolumeDir([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    $p = $dir.Trim().Trim('"')
    if ($p.EndsWith("\")) { $p = $p.Substring(0, $p.Length - 1) }
    return (Test-Path (Join-Path $p "docs\gui\English.txt"))
}

Write-Host "=============================================="
Write-Host " Resolume Arena 6 恢复英文界面"
Write-Host "=============================================="

if (-not (Test-Path (Join-Path $Bak "gui\English.txt"))) {
    Write-Host "✗ 找不到备份：$Bak\gui\English.txt" -ForegroundColor Red
    Write-Host "  可用 Resolume 安装包重新安装程序来恢复。"
    if (-not $Quiet) { Read-Host "按回车键退出" }
    exit 1
}

$App = $AppDir
if (-not (Test-ResolumeDir $App)) {
    foreach ($c in @(
        (Join-Path $env:ProgramFiles "Resolume Arena 6"),
        (Join-Path ${env:ProgramFiles(x86)} "Resolume Arena 6")
    )) { if (Test-ResolumeDir $c) { $App = $c; break } }
}
if (-not $App) {
    $typed = Read-Host "请输入 Resolume Arena 6 安装目录"
    if (-not (Test-ResolumeDir $typed)) {
        Write-Host "✗ 目录无效" -ForegroundColor Red
        if (-not $Quiet) { Read-Host "按回车键退出" }
        exit 1
    }
    $App = $typed
}

$App  = $App.Trim().Trim('"').TrimEnd("\")
$gui  = Join-Path $App "docs\gui"
$help = Join-Path $App "docs\help"
Write-Host "→ 程序目录：$App"

$procs = Get-Process -Name "Arena" -ErrorAction SilentlyContinue
if ($procs) {
    Write-Host "→ 正在关闭 Resolume..."
    $procs | ForEach-Object { try { $_.CloseMainWindow() | Out-Null } catch { } }
    Start-Sleep -Seconds 3
    Get-Process -Name "Arena" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Kill() } catch { } }
    Start-Sleep -Seconds 1
}

Write-Host "→ 还原语言文件..."
Copy-Item (Join-Path $Bak "gui\English.txt") (Join-Path $gui "English.txt") -Force
if (Test-Path (Join-Path $Bak "gui\简体字.txt")) {
    Copy-Item (Join-Path $Bak "gui\简体字.txt") (Join-Path $gui "简体字.txt") -Force
}
if (Test-Path (Join-Path $Bak "help\English.xml")) {
    Copy-Item (Join-Path $Bak "help\English.xml") (Join-Path $help "English.xml") -Force
}

Write-Host ""
Write-Host "✓ 已恢复英文界面，重新打开 Resolume Arena 6 即可。" -ForegroundColor Green
Write-Host ""
if (-not $Quiet) { Read-Host "按回车键退出" }
