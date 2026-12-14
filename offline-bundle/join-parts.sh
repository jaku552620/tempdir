#!/usr/bin/env bash
# Rejoin files that were split into *.partNNN (GitHub's 100MB per-file limit) and check their SHA256.
# Usage (Linux): bash ./join-parts.sh
set -u
cd "$(dirname "$0")"
while read -r sum rel; do
  ls "$rel".part* >/dev/null 2>&1 || { echo "no parts for $rel"; continue; }
  cat $(ls "$rel".part* | sort) > "$rel"
  echo "$sum  $rel" | sha256sum -c -
done <<'EOF'
ee1a9d21240778c998fb6277d26e60a7bdf0f852b51c2c41ec47c0e0bcac62b8 cli/cpd-cli/cpd-cli-linux-EE-14.3.1.tgz
bf0faf9e24d959b77526ae5380e31992a8972631cbf4b376fb0ed9240743b6b9 cli/cpdctl/cpdctl_windows_amd64.zip
EOF
