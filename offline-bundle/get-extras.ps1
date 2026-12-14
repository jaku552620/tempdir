# Download the files that are not redistributed in this repo's Release, straight from their official sources.
# No login needed. Each file is checked against a pinned SHA256.
# Usage: pwsh ./get-extras.ps1 [-Out ./extras]
param([string]$Out = "$PSScriptRoot/extras")
$ProgressPreference = 'SilentlyContinue'
New-Item -ItemType Directory -Force $Out | Out-Null
$files = @(
  # Oracle JDBC (Oracle FUTC) - Maven Central
  @{ url = 'https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc11/23.26.4.0.0/ojdbc11-23.26.4.0.0.jar'; sha256 = 'df977e9291499cd4ceee7d577462c285987dd2ad0216637c0865eb98956a9e6e' },
  # Db2 JDBC (IBM IPLA) - Maven Central
  @{ url = 'https://repo1.maven.org/maven2/com/ibm/db2/jcc/12.1.5.0/jcc-12.1.5.0.jar'; sha256 = '04150111a29370247d162c3f05b8e938bf1314f19a63ad9a5302d88dd478e8e8' },
  # IBM cpdctl v1.10.69 - github.com/IBM/cpdctl
  @{ url = 'https://github.com/IBM/cpdctl/releases/download/v1.10.69/cpdctl_linux_amd64.tar.gz'; sha256 = 'c38262aa8047f2d0324df9a9584f14d918d1c7efcc40c57c0ca856f9ffc450a9' },
  @{ url = 'https://github.com/IBM/cpdctl/releases/download/v1.10.69/cpdctl_windows_amd64.zip'; sha256 = 'bf0faf9e24d959b77526ae5380e31992a8972631cbf4b376fb0ed9240743b6b9' },
  # IBM cpd-cli v14.3.1.16 (Linux EE) - github.com/IBM/cpd-cli
  @{ url = 'https://github.com/IBM/cpd-cli/releases/download/v14.3.1.16/cpd-cli-linux-EE-14.3.1.tgz'; sha256 = 'ee1a9d21240778c998fb6277d26e60a7bdf0f852b51c2c41ec47c0e0bcac62b8' }
)
foreach ($x in $files) {
  $f = Join-Path $Out (Split-Path $x.url -Leaf)
  try { Invoke-WebRequest $x.url -OutFile $f } catch { Write-Warning "download failed: $($x.url)"; continue }
  $h = (Get-FileHash $f -Algorithm SHA256).Hash.ToLower()
  if ($h -ne $x.sha256) { Write-Warning "checksum mismatch: $f"; continue }
  "OK  {0,8:N1} MB  {1}" -f ((Get-Item $f).Length / 1MB), (Split-Path $f -Leaf)
}
