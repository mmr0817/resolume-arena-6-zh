# Resolume Arena 6 简体中文汉化 —— Windows 安装脚本
# 由「安装汉化.bat」调用（会自动请求管理员权限）

param(
    [string]$AppDir = "",
    [switch]$Quiet
)

$ErrorActionPreference = "Stop"

$Pkg = Split-Path -Parent $PSScriptRoot          # ...\Resolume汉化包-Windows 或 <repo>\windows
$Candidates = @(
    (Join-Path $Pkg "translations"),
    (Join-Path (Split-Path -Parent $Pkg) "translations")
)
$Src = $null
foreach ($c in $Candidates) {
    if (Test-Path (Join-Path $c "gui\zh-CN.txt")) { $Src = $c; break }
}
if (-not $Src) {
    Write-Host "✗ 找不到 translations 目录，请完整解压后再运行。" -ForegroundColor Red
    if (-not $Quiet) { Read-Host "按回车键退出" }
    exit 1
}

$Bak = Join-Path $env:LOCALAPPDATA "ResolumeZh\backup"

function Test-ResolumeDir([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    $p = $dir.Trim().Trim('"')
    if ($p.EndsWith("\")) { $p = $p.Substring(0, $p.Length - 1) }
    return (Test-Path (Join-Path $p "docs\gui\English.txt"))
}

function Find-Resolume {
    $cands = @()
    if ($env:ProgramFiles)        { $cands += (Join-Path $env:ProgramFiles "Resolume Arena 6") }
    if (${env:ProgramFiles(x86)}) { $cands += (Join-Path ${env:ProgramFiles(x86)} "Resolume Arena 6") }
    $cands += "C:\Program Files\Resolume Arena 6"
    $cands += "D:\Program Files\Resolume Arena 6"
    foreach ($c in $cands) { if (Test-ResolumeDir $c) { return $c } }
    $regPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($rp in $regPaths) {
        $items = @()
        try { $items = Get-ItemProperty $rp -ErrorAction SilentlyContinue } catch { }
        foreach ($it in $items) {
            if ($it.DisplayName -like "Resolume*" -and $it.InstallLocation) {
                if (Test-ResolumeDir $it.InstallLocation) { return $it.InstallLocation.TrimEnd("\") }
            }
        }
    }
    return $null
}

Write-Host "=============================================="
Write-Host " Resolume Arena 6 简体中文汉化（Windows）"
Write-Host "=============================================="

$App = $AppDir
if (-not (Test-ResolumeDir $App)) { $App = Find-Resolume }
if (-not $App) {
    Write-Host "✗ 没有自动找到 Resolume Arena 6。" -ForegroundColor Yellow
    Write-Host "  请把 Resolume Arena 6 安装文件夹拖进本窗口后回车（通常在"
    Write-Host "  C:\Program Files\Resolume Arena 6 ）"
    $typed = Read-Host "安装目录"
    if (-not (Test-ResolumeDir $typed)) {
        Write-Host "✗ 目录无效：该目录下没有 docs\gui\English.txt" -ForegroundColor Red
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

# 只备份一次；如果当前文件已经是中文，说明装过汉化，不覆盖已有备份
if (-not (Test-Path (Join-Path $Bak "gui\English.txt"))) {
    $already = $false
    try {
        $head = Get-Content (Join-Path $gui "English.txt") -TotalCount 20 -Encoding UTF8
        if (($head -join "`n") -match "载入合成") { $already = $true }
    } catch { }
    if ($already) {
        Write-Host "! 检测到已安装过汉化，跳过备份（如需重装备份请先运行 恢复英文.bat）" -ForegroundColor Yellow
    } else {
        Write-Host "→ 备份原始语言文件到：$Bak"
        New-Item -ItemType Directory -Force -Path (Join-Path $Bak "gui")  | Out-Null
        New-Item -ItemType Directory -Force -Path (Join-Path $Bak "help") | Out-Null
        Copy-Item (Join-Path $gui "*.txt") $Bak"\gui" -Force
        if (Test-Path (Join-Path $help "*.xml")) { Copy-Item (Join-Path $help "*.xml") $Bak"\help" -Force }
    }
}

Write-Host "→ 安装界面汉化文件..."
Copy-Item (Join-Path $Src "gui\zh-CN.txt") (Join-Path $gui "English.txt") -Force
Copy-Item (Join-Path $Src "gui\zh-CN.txt") (Join-Path $gui "简体字.txt") -Force
if (Test-Path (Join-Path $Src "help\zh-CN.xml")) {
    Write-Host "→ 安装帮助面板中文内容..."
    Copy-Item (Join-Path $Src "help\zh-CN.xml") (Join-Path $help "English.xml") -Force
}

Write-Host ""
Write-Host "✓ 汉化完成！重新打开 Resolume Arena 6 即为中文界面。" -ForegroundColor Green
Write-Host "  菜单栏 View → Language 里仍显示 English，属正常现象。"
Write-Host "  恢复英文：运行「恢复英文.bat」；备份在：$Bak"
Write-Host ""
if (-not $Quiet) { Read-Host "按回车键退出" }
