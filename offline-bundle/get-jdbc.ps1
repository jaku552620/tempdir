# Download the JDBC drivers that are not redistributed in the Release, straight from Maven Central.
# Usage: pwsh ./get-jdbc.ps1 [-Out ./jdbc]
param([string]$Out = "$PSScriptRoot/jdbc")
$ProgressPreference = 'SilentlyContinue'
New-Item -ItemType Directory -Force $Out | Out-Null
$base = 'https://repo1.maven.org/maven2'
$jars = @(
  @{ path = 'com/oracle/database/jdbc/ojdbc11/23.26.4.0.0/ojdbc11-23.26.4.0.0.jar'; sha256 = 'df977e9291499cd4ceee7d577462c285987dd2ad0216637c0865eb98956a9e6e' },
  @{ path = 'com/ibm/db2/jcc/12.1.5.0/jcc-12.1.5.0.jar'; sha256 = '04150111a29370247d162c3f05b8e938bf1314f19a63ad9a5302d88dd478e8e8' }
)
foreach ($j in $jars) {
  $f = Join-Path $Out (Split-Path $j.path -Leaf)
  Invoke-WebRequest "$base/$($j.path)" -OutFile $f
  $h = (Get-FileHash $f -Algorithm SHA256).Hash.ToLower()
  if ($j.sha256 -and $h -ne $j.sha256) { Write-Error "checksum mismatch: $f"; continue }
  "{0}  {1}" -f $h, (Split-Path $f -Leaf)
}
