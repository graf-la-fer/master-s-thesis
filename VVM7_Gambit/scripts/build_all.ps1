# =============================================================================
# Rebuild all 6 VVM-7 subdomains in Gambit 2.4.6 batch mode
# Run from anywhere: powershell -ExecutionPolicy Bypass -File build_all.ps1
# =============================================================================
$ErrorActionPreference = "Stop"
$GambitExe = "C:\Fluent.Inc\ntbin\ntx86\gambit.exe"
$RootDir   = Split-Path -Parent $PSScriptRoot
$ScriptDir = Join-Path $RootDir "scripts"
$DbsDir    = Join-Path $RootDir "dbs"
$MeshDir   = Join-Path $RootDir "mesh"

New-Item -ItemType Directory -Force -Path $DbsDir, $MeshDir | Out-Null

$Jobs = @(
  @{ Name = "M1";  File = "01_M1.jou"  },
  @{ Name = "VNA"; File = "02_VNA.jou" },
  @{ Name = "K1";  File = "03_K1.jou"  },
  @{ Name = "K2";  File = "04_K2.jou"  },
  @{ Name = "SA";  File = "05_SA.jou"  },
  @{ Name = "M2";  File = "06_M2.jou"  }
)

Push-Location $ScriptDir
try {
  foreach ($job in $Jobs) {
    $name = $job.Name
    Write-Host "Building subdomain $name ($($job.File))..." -ForegroundColor Cyan
    Remove-Item (Join-Path $DbsDir "$name.*") -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $MeshDir "$name.msh") -Force -ErrorAction SilentlyContinue
    Start-Process -FilePath $GambitExe -ArgumentList "-skipstartup","-new","-id","run_$name","-inputfile",$job.File -Wait
    $msh = Join-Path $MeshDir "$name.msh"
    if (Test-Path $msh) {
      Write-Host "  OK -> $msh ($([Math]::Round((Get-Item $msh).Length/1MB, 2)) MB)" -ForegroundColor Green
    } else {
      Write-Host "  FAILED -> check $DbsDir\$name.trn" -ForegroundColor Red
    }
  }
} finally {
  Pop-Location
}
