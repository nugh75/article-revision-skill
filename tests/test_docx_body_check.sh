#!/usr/bin/env bash
set -euo pipefail

SKILL_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT

STRICT_SYNC=true
# Load only the function under test from the script.
eval "$(sed -n '/^docx_body_has_text() {/,/^}/p' "$SKILL_ROOT/scripts/sync_current.sh")"

make_docx() {
  local out="$1" body="$2"
  mkdir -p "$TEST_ROOT/pkg/word"
  printf '<w:document><w:body><w:p><w:r><w:t>%s</w:t></w:r></w:p></w:body></w:document>' \
    "$body" > "$TEST_ROOT/pkg/word/document.xml"
  (cd "$TEST_ROOT/pkg" && zip -qr "$out" word)
}

make_docx "$TEST_ROOT/text.docx" "Bibliografia Hello world"
make_docx "$TEST_ROOT/bib-only.docx" "Bibliografia"

docx_body_has_text "$TEST_ROOT/text.docx"
if docx_body_has_text "$TEST_ROOT/bib-only.docx"; then
  echo "FAIL: bibliography-only docx reported as having body text" >&2
  exit 1
fi
echo "ok"
