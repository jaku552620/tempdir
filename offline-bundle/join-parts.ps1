# Rejoin files that were split into *.partNNN (GitHub's 100MB per-file limit) and check their SHA256.
# Usage (Windows): pwsh ./join-parts.ps1     (or: powershell -ExecutionPolicy Bypass -File .\join-parts.ps1)
$expected = @{
  'cli/cpd-cli/cpd-cli-linux-EE-14.3.1.tgz' = 'ee1a9d21240778c998fb6277d26e60a7bdf0f852b51c2c41ec47c0e0bcac62b8'
  'cli/cpdctl/cpdctl_windows_amd64.zip'     = 'bf0faf9e24d959b77526ae5380e31992a8972631cbf4b376fb0ed9240743b6b9'
}
foreach ($rel in $expected.Keys) {
  $target = Join-Path $PSScriptRoot $rel
  $parts = Get-ChildItem "$target.part*" | Sort-Object Name
  if (-not $parts) { Write-Warning "no parts for $rel"; continue }
  $out = [IO.File]::Create($target)
  foreach ($p in $parts) { $in = [IO.File]::OpenRead($p.FullName); $in.CopyTo($out); $in.Close() }
  $out.Close()
  $h = (Get-FileHash $target -Algorithm SHA256).Hash.ToLower()
  if ($h -eq $expected[$rel]) { "OK        $rel" } else { Write-Warning "MISMATCH  $rel" }
}
