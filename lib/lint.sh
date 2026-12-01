#!/usr/bin/env bash
# shallow lint for generated prompt files

set -eu

lint_file() {
  file="$1"
  status=0
  if [ ! -s "$file" ]; then
    printf '%s: empty\n' "$file"
    return 1
  fi
  head -n 1 "$file" | grep -q '^# ' || {
    printf '%s: missing title\n' "$file"
    status=1
  }
  grep -q '^version:' "$file" || {
    printf '%s: missing version\n' "$file"
    status=1
  }
  grep -q '^## system' "$file" || {
    printf '%s: missing system section\n' "$file"
    status=1
  }
  if ! awk 'length > 120 { exit 1 }' "$file"; then
    printf '%s: line too long\n' "$file"
    status=1
  fi
  return "$status"
}

lint_dir() {
  dir="$1"
  failures=0
  for file in "$dir"/*.md; do
    [ -e "$file" ] || continue
    if ! lint_file "$file"; then
      failures=$((failures + 1))
    fi
  done
  return "$failures"
}
