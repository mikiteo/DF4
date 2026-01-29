[CmdletBinding(PositionalBinding=$false)]
param()

$ErrorActionPreference = "Stop"

$RepoDir = $PSScriptRoot
if (-not $RepoDir) { throw "PSScriptRoot is null. Run as: .\build.ps1" }
$RepoDir = (Resolve-Path $RepoDir).Path

$PyScriptA = Join-Path $RepoDir "scripts\build.py"
$PyScriptB = Join-Path $RepoDir "tools\build_app.py"

$PyScript = $null
if (Test-Path $PyScriptA) { $PyScript = $PyScriptA }
elseif (Test-Path $PyScriptB) { $PyScript = $PyScriptB }
else { throw "Python build script not found. Expected: scripts\build.py OR tools\build_app.py" }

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

function FindVitisBat {
  if ($env:VITIS_BAT -and (Test-Path $env:VITIS_BAT)) {
    return (Resolve-Path $env:VITIS_BAT).Path
  }

  $c = New-Object System.Collections.Generic.List[object]

  try {
    $cmd = (Get-Command vitis.bat -ErrorAction SilentlyContinue).Path
    if ($cmd) { AddCand $c $cmd }
  } catch {}

  $roots = @()
  foreach ($k in @("XILINX_VITIS","XILINX","AMD_XILINX")) {
    $v = [Environment]::GetEnvironmentVariable($k)
    if ($v -and (Test-Path $v)) { $roots += $v }
  }
  foreach ($r in @("C:\Xilinx","C:\AMDDesignTools","C:\AMD\Xilinx")) {
    if (Test-Path $r) { $roots += $r }
  }
  $roots = $roots | Select-Object -Unique

  foreach ($r in $roots) {
    $a = Join-Path $r "Vitis"
    if (Test-Path $a) {
      Get-ChildItem $a -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        AddCand $c (Join-Path $_.FullName "bin\vitis.bat")
      }
    }

    Get-ChildItem $r -Directory -ErrorAction SilentlyContinue | ForEach-Object {
      AddCand $c (Join-Path $_.FullName "Vitis\bin\vitis.bat")
    }
  }

  $best = $c | Sort-Object Score -Descending | Select-Object -First 1
  if ($best) { return $best.Path }
  return $null
}

$VitisBat = FindVitisBat
if (-not $VitisBat) {
  Write-Host "ERROR: Could not auto-discover vitis.bat."
  Write-Host 'Optional override: $env:VITIS_BAT="C:\Xilinx\Vitis\2025.2\bin\vitis.bat"'
  exit 3
}

Write-Host "Repo:   $RepoDir"
Write-Host "Vitis:  $VitisBat"
Write-Host "Script: $PyScript"

$argList = @("-s", $PyScript)
if ($args.Count -gt 0) {
  $argList += $args
}

$proc = Start-Process -FilePath $VitisBat `
  -ArgumentList $argList `
  -WorkingDirectory $RepoDir `
  -Wait -NoNewWindow -PassThru

exit $proc.ExitCode

