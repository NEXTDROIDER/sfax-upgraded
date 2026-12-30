#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG="$ROOT/packages/catalog.json"
BUILDER="$ROOT/build/apps/build_sfx"
OUT="$ROOT/apt/aarch64"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
command -v jq >/dev/null || { echo "Missing jq: pkg install jq"; exit 1; }
command -v zip >/dev/null || { echo "Missing zip: pkg install zip"; exit 1; }
mkdir -p "$OUT"
count=0
while IFS= read -r item; do
  name="$(jq -r '.name' <<<"$item")"
  version="$(jq -r '.version' <<<"$item")"
  description="$(jq -r '.description' <<<"$item")"
  app="$WORK/$name"
  mkdir -p "$app"
  jq '{name,version,architecture:"all",dependencies:[],description,category}' <<<"$item" > "$app/manifest.json"
  mapfile -t pkgs < <(jq -r '.termux_packages[]' <<<"$item")
  {
    echo '#!/data/data/com.termux/files/usr/bin/bash'
    echo 'set -euo pipefail'
    echo 'if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then echo "This package must be installed inside Termux." >&2; exit 1; fi'
    printf 'pkg install -y'
    printf ' %q' "${pkgs[@]}"
    printf '\n'
  } > "$app/install.sh"
  chmod +x "$app/install.sh"
  bash "$BUILDER" "$app" "$OUT"
  count=$((count+1))
done < <(jq -c '.[]' "$CATALOG")
echo "Built $count SFAX packages in $OUT"
