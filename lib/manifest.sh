#!/usr/bin/env bash
# manifest read and write helpers

set -eu

write_manifest() {
  root="$1"
  name="$2"
  shift 2
  target="$root/$name"
  tmp="$target.tmp"
  {
    printf '{\n'
    printf '  "schema": 1,\n'
    printf '  "entries": [\n'
    first=1
    for entry in "$@"; do
      if [ "$first" -eq 1 ]; then
        first=0
      else
        printf ',\n'
      fi
      printf '    {"name": "%s", "file": "%s.md", "version": 1}' \
        "$(json_escape "$entry")" "$(json_escape "$entry")"
    done
    printf '\n  ]\n'
    printf '}\n'
  } >"$tmp"
  mv "$tmp" "$target"
}

manifest_entries() {
  python3 - "$1" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
for item in data.get("entries", []):
    print(item["name"])
PY
}

manifest_count() {
  python3 - "$1" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
print(len(data.get("entries", [])))
PY
}
