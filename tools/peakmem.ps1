# tools/peakmem.ps1: run a program and print its peak memory in MB (sampled every 10 ms).
# Used by tools/gate.sh (memory part of the speed gate). Usage: powershell -File peakmem.ps1 PROGRAM [ARGS]
param([string]$prog, [string]$argStr = "")
$psi = New-Object System.Diagnostics.ProcessStartInfo $prog, $argStr
$psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true
$p = [System.Diagnostics.Process]::Start($psi)
$peak = 0; $t0 = Get-Date
while (-not $p.HasExited -and ((Get-Date) - $t0).TotalSeconds -lt 120) {
  try { $p.Refresh(); if ($p.PeakWorkingSet64 -gt $peak) { $peak = $p.PeakWorkingSet64 } } catch {}
  Start-Sleep -Milliseconds 10
}
if (-not $p.HasExited) { $p.Kill() }
[int]($peak / 1MB)
