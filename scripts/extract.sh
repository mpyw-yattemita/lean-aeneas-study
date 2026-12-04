#!/usr/bin/env bash
# Regenerate the Lean translation: Rust -> LLBC (Charon) -> Lean (Aeneas).
# Downloads the pinned Aeneas release (which bundles Charon) into .aeneas/.
set -euo pipefail

# Keep in sync with `rev` in lean/lakefile.toml.
AENEAS_TAG=nightly-2026.12.03-bdd300b

root=$(cd "$(dirname "$0")/.." && pwd)

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) asset=aeneas-linux-x86_64 ;;
  Linux-aarch64) asset=aeneas-linux-aarch64 ;;
  Darwin-arm64) asset=aeneas-macos-aarch64 ;;
  *) echo "unsupported platform: $(uname -s)-$(uname -m)" >&2; exit 1 ;;
esac

dir="$root/.aeneas/$AENEAS_TAG"
if [ ! -d "$dir" ]; then
  mkdir -p "$dir"
  curl -fsSL "https://github.com/AeneasVerif/aeneas/releases/download/$AENEAS_TAG/$asset.tar.gz" |
    tar xz -C "$dir"
fi

find_bin() {
  find "$dir" -name "$1" \( -type f -o -type l \) -perm -u+x | head -1
}
aeneas=$(find_bin aeneas)
charon=$(find_bin charon)

(cd "$root/rust" && "$charon" cargo --preset=aeneas)
llbc=$(find "$root/rust" -maxdepth 2 -name '*.llbc' | head -1)
# -loops-to-rec: the Aeneas docs recommend it for proofs. The default
# `loop` combinator has less proof support for now.
"$aeneas" -backend lean -loops-to-rec -dest "$root/lean" "$llbc"
