#!/bin/bash
# tools/build.sh <folder with your game> <prod.keys> [iphone|ipad|mac]
# The result is local/Pragmata.ipa (unsigned), or for mac the command that starts the test version.
set -euo pipefail
[ $# -ge 2 ] || { sed -n '2,3p' "$0"; exit 1; }
abs() { (cd "$(dirname "$1")" && echo "$PWD/$(basename "$1")"); }
game=$(abs "$1"); keys=$(abs "$2"); target=${3:-iphone}
cd "$(dirname "$0")/.."; root=$PWD
[ -f nx18/.pragmata-patched ] || { echo "run tools/setup.sh first"; exit 1; }
mkdir -p local
# only the pipelines seen in play are built ahead: all 47,709 would not fit in one archive
export DM_PSO_OFFLINE_PAIRS="$root/data/shader-pairs.tsv"
common=("$game" -k "$keys" --title-id 0400C76024710000 --app-name PRAGMATA --work-dir "$root/local/build" --progress lines)
cd nx18; export PATH="$PWD/.venv/bin:$PATH"
case $target in
  iphone|ipad) python scripts/build_ipa_from_nsp.py "${common[@]}" --platform ios --device "$target" -o "$root/local/Pragmata.ipa" ;;
  mac) python scripts/build_ipa_from_nsp.py "${common[@]}" --platform mac; echo "Start it with the command above" ;;
  *) echo "unknown target: $target"; exit 1 ;;
esac
