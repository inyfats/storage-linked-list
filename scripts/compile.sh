#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOLC_BIN="${SOLC_BIN:-solc}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/build}"

if ! command -v "$SOLC_BIN" >/dev/null 2>&1; then
  printf 'error: solc binary not found: %s\n' "$SOLC_BIN" >&2
  exit 127
fi

mkdir -p "$OUT_DIR"
"$SOLC_BIN" --version
"$SOLC_BIN" --optimize --bin --abi "$ROOT_DIR/StorageLinkedList.sol" -o "$OUT_DIR" --overwrite
printf 'wrote artifacts to %s\n' "$OUT_DIR"
