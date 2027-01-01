#!/usr/bin/env bash
# smoke tests for prompts-init

set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0

check() {
  label="$1"
  shift
  if "$@"; then
    printf 'ok   %s\n' "$label"
    pass=$((pass + 1))
  else
    printf 'fail %s\n' "$label"
    fail=$((fail + 1))
  fi
}

test_writes_manifest() {
  "$repo_root/bin/prompts-init" -r "$tmp/a" -n "alpha,beta" >/dev/null 2>&1
  [ -f "$tmp/a/manifest.json" ]
}

test_writes_prompts() {
  [ -f "$tmp/a/alpha.md" ] && [ -f "$tmp/a/beta.md" ]
}

test_manifest_entries() {
  python3 - "$tmp/a/manifest.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
names = [item["name"] for item in data["entries"]]
assert names == ["alpha", "beta"], names
assert data["schema"] == 1
PY
}

test_manifest_count() {
  python3 - "$tmp/a/manifest.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
assert len(data["entries"]) >= 1
PY
}

test_skip_existing() {
  before=$(sha256sum "$tmp/a/alpha.md" | cut -d' ' -f1)
  "$repo_root/bin/prompts-init" -r "$tmp/a" -n "alpha" >/dev/null 2>&1
  after=$(sha256sum "$tmp/a/alpha.md" | cut -d' ' -f1)
  [ "$before" = "$after" ]
}

test_force_overwrites() {
  printf 'broken\n' >"$tmp/a/beta.md"
  "$repo_root/bin/prompts-init" -r "$tmp/a" -n "beta" --force >/dev/null 2>&1
  grep -q '^version: 1$' "$tmp/a/beta.md"
}

test_lint_rejects_bad_file() {
  mkdir -p "$tmp/b"
  printf 'no header\n' >"$tmp/b/bad.md"
  if "$repo_root/bin/prompts-init" -r "$tmp/b" -n "bad" --lint >/dev/null 2>&1; then
    return 1
  fi
  return 0
}

test_lint_passes_clean_tree() {
  "$repo_root/bin/prompts-init" -r "$tmp/c" -n "gamma" --lint >/dev/null 2>&1
}

test_unknown_flag_fails() {
  if "$repo_root/bin/prompts-init" --nope >/dev/null 2>&1; then
    return 1
  fi
  return 0
}

check "manifest written" test_writes_manifest
check "prompt files written" test_writes_prompts
check "manifest entries ordered" test_manifest_entries
check "manifest count readable" test_manifest_count
check "existing files kept" test_skip_existing
check "force rewrites files" test_force_overwrites
check "lint rejects missing header" test_lint_rejects_bad_file
check "lint passes on clean tree" test_lint_passes_clean_tree
check "unknown flag rejected" test_unknown_flag_fails

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
