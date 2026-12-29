[CmdletBinding()]
param(
  [string]$Message = "",
  [int]$ProxyPort = 7897
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSCommandPath
Set-Location -LiteralPath $repoRoot

function Stop-Sync {
  param([string]$Reason)
  Write-Host ""
  Write-Host "[同步失败] $Reason" -ForegroundColor Red
  exit 1
}

function Test-LocalPort {
  param([int]$Port)
  $client = New-Object System.Net.Sockets.TcpClient
  try {
    $client.Connect("127.0.0.1", $Port)
    return $true
  } catch {
    return $false
  } finally {
    $client.Close()
  }
}

if (-not (Test-Path -LiteralPath (Join-Path $repoRoot ".git"))) {
  Stop-Sync "当前目录不是 Git 仓库：$repoRoot"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Stop-Sync "找不到 git，请先安装 Git。"
}

Write-Host "仓库：$repoRoot" -ForegroundColor Cyan

if (Get-Command hugo -ErrorAction SilentlyContinue) {
  Write-Host "正在检查 Hugo 构建..." -ForegroundColor Cyan
  $checkDir = Join-Path $env:TEMP ("sawa-sync-check-" + [guid]::NewGuid().ToString("N"))
  & hugo --minify -d $checkDir
  $buildCode = $LASTEXITCODE
  Remove-Item -LiteralPath $checkDir -Recurse -Force -ErrorAction SilentlyContinue
  if ($buildCode -ne 0) {
    Stop-Sync "Hugo 构建失败，请先修复错误。"
  }
} else {
  Write-Host "未找到 Hugo，跳过构建检查。" -ForegroundColor Yellow
}

$changes = & git status --porcelain
if (-not $changes) {
  Write-Host "没有需要同步的改动。" -ForegroundColor Yellow
  exit 0
}

Write-Host "发现以下未提交改动：" -ForegroundColor Cyan
& git status --short

if ([string]::IsNullOrWhiteSpace($Message)) {
  $Message = "sync: " + (Get-Date -Format "yyyy-MM-dd HH:mm")
}

& git add -A
if ($LASTEXITCODE -ne 0) {
  Stop-Sync "git add 失败。"
}

& git commit -m $Message
if ($LASTEXITCODE -ne 0) {
  Stop-Sync "git commit 失败。"
}

$branch = (& git rev-parse --abbrev-ref HEAD).Trim()
if ($branch -eq "HEAD" -or [string]::IsNullOrWhiteSpace($branch)) {
  Stop-Sync "当前没有处于可用分支上。"
}

$useProxy = Test-LocalPort -Port $ProxyPort
if ($useProxy) {
  Write-Host "检测到本机代理 127.0.0.1:$ProxyPort，正在推送..." -ForegroundColor Cyan
  $proxy = "http://127.0.0.1:$ProxyPort"
  & git -c "http.proxy=$proxy" -c "https.proxy=$proxy" push origin $branch
} else {
  Write-Host "未检测到本机代理，正在直接推送..." -ForegroundColor Cyan
  & git push origin $branch
}

if ($LASTEXITCODE -ne 0) {
  Stop-Sync "push 失败。请检查网络、代理端口或 GitHub 登录状态。"
}

Write-Host ""
Write-Host "同步完成：$Message" -ForegroundColor Green
Write-Host "线上：https://sawa-aaaa.github.io/"
Write-Host "GitHub Pages 通常需要 30-60 秒更新。"
exit 0
