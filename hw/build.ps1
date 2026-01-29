[CmdletBinding(PositionalBinding=$false)]
param(
  [Alias("m")]
  [string]$Mode = "tcl",

  [Alias("cln")]
  [switch]$Clean
)

$ErrorActionPreference = "Stop"

$RepoDir = $PSScriptRoot
if (-not $RepoDir) { throw "PSScriptRoot is null. Run as: .\build.ps1" }
$RepoDir = (Resolve-Path $RepoDir).Path

$ProjectDir = Join-Path $RepoDir "project"
$TclPath    = Join-Path $RepoDir "scripts\build.tcl"

function VersionScore([string]$p) {
  if ($p -match '(\d{4})\.(\d+)') { return ([int]$Matches[1] * 100) + [int]$Matches[2] }
  return -1
}

function AddCand($list, [string]$p) {
  if ([string]::IsNullOrWhiteSpace($p)) { return }
  if (Test-Path $p) {
    $rp = (Resolve-Path $p).Path
    $list.Add([pscustomobject]@{ Path=$rp; Score=(VersionScore $rp) }) | Out-Null
  }
}

function FindVivadoBat {
  if ($env:VIVADO_BAT -and (Test-Path $env:VIVADO_BAT)) {
    return (Resolve-Path $env:VIVADO_BAT).Path
  }

  $c = New-Object System.Collections.Generic.List[object]

  try {
    $cmd = (Get-Command vivado.bat -ErrorAction SilentlyContinue).Path
    if ($cmd) { AddCand $c $cmd }
  } catch {}

  $roots = @()
  foreach ($k in @("XILINX_VIVADO","XILINX","AMD_XILINX")) {
    $v = [Environment]::GetEnvironmentVariable($k)
    if ($v -and (Test-Path $v)) { $roots += $v }
  }
  foreach ($r in @("C:\Xilinx","C:\AMDDesignTools","C:\AMD\Xilinx")) {
    if (Test-Path $r) { $roots += $r }
  }
  $roots = $roots | Select-Object -Unique

  foreach ($r in $roots) {
    $a = Join-Path $r "Vivado"
    if (Test-Path $a) {
      Get-ChildItem $a -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        AddCand $c (Join-Path $_.FullName "bin\vivado.bat")
      }
    }
    Get-ChildItem $r -Directory -ErrorAction SilentlyContinue | ForEach-Object {
      AddCand $c (Join-Path $_.FullName "Vivado\bin\vivado.bat")
    }
  }

  $best = $c | Sort-Object Score -Descending | Select-Object -First 1
  if ($best) { return $best.Path }
  return $null
}

if ($Clean) {
  if (Test-Path $ProjectDir) { Remove-Item -Recurse -Force $ProjectDir }
  exit 0
}

if (-not (Test-Path $TclPath)) { throw "build.tcl not found: $TclPath" }
if (-not (Test-Path $ProjectDir)) { New-Item -ItemType Directory -Path $ProjectDir | Out-Null }

$VivadoBat = FindVivadoBat
if (-not $VivadoBat) {
  Write-Host "ERROR: Could not auto-discover vivado.bat."
  Write-Host 'Optional override: $env:VIVADO_BAT="C:\Xilinx\Vivado\2025.1\bin\vivado.bat"'
  exit 3
}

Write-Host "Repo:     $RepoDir"
Write-Host "Project:  $ProjectDir"
Write-Host "Vivado:   $VivadoBat"
Write-Host "Mode:     $Mode"
Write-Host "Tcl:      $TclPath"

$proc = Start-Process -FilePath $VivadoBat `
  -ArgumentList @("-nojournal","-nolog","-mode",$Mode,"-source",$TclPath) `
  -WorkingDirectory $ProjectDir `
  -Wait -NoNewWindow -PassThru

exit $proc.ExitCode
