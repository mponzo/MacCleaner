#!/bin/zsh
# Dev / local-build helper: strip Gatekeeper quarantine from a MacCleaner.app
# you built yourself (dist/ or a local install from Scripts/install.sh).
#
# Do NOT use this on internet downloads. Public releases should be notarized
# DMG/ZIP from GitHub Releases — clearing quarantine bypasses Gatekeeper.
set -euo pipefail

TARGETS=(
  "${1:-}"
  "$HOME/Applications/MacCleaner.app"
  "/Applications/MacCleaner.app"
  "$(cd "$(dirname "$0")/.." && pwd)/dist/MacCleaner.app"
)

cleared=0
for app in "${TARGETS[@]}"; do
  [[ -z "$app" || ! -d "$app" ]] && continue
  if xattr -p com.apple.quarantine "$app" >/dev/null 2>&1; then
    echo "==> Clearing quarantine: $app"
    xattr -cr "$app"
    cleared=1
  else
    echo "==> No quarantine on: $app"
  fi
done

if [[ "$cleared" -eq 0 && -z "${1:-}" ]]; then
  cat <<EOF
No quarantined MacCleaner.app found in ~/Applications, /Applications, or dist/.

Usage (local/dev builds only):
  ./Scripts/clear-quarantine.sh /path/to/MacCleaner.app

Do not clear quarantine on builds downloaded from the internet.
End users should install notarized DMG/ZIP from GitHub Releases.

For maintainers (notarize so downloaders need no workaround):
  store notary credentials → ./Scripts/sign-and-notarize.sh
  See docs/NOTARIZATION.md
EOF
  exit 1
fi

echo "Done. Open with: open \"${1:-$HOME/Applications/MacCleaner.app}\""
