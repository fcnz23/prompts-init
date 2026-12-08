# prompts-init

A prompts directory drifts: half the files have a version line, half do not,
and nothing records what exists. This bootstrap makes the directory, writes a
manifest, and keeps the shape boring enough to diff.

## What it does

- creates the root directory and one markdown file per prompt name
- writes `manifest.json` with schema, file name, and version per entry
- keeps existing prompt files unless `--force` is passed
- `--lint` checks title, `version:` line, `## system` block, line length
- exits non-zero on unknown flags or invalid json

## Usage

```sh
bin/prompts-init -r prompts -n "classify,summarize" --lint
```

Tail of a clean run:

```text
write prompts/classify.md
write prompts/summarize.md
write prompts/manifest.json
lint ok (2 files)
done: /home/me/work/prompts
```

## Layout

```text
bin/prompts-init     entry point and flag parsing
lib/util.sh          logging, path, json helpers
lib/manifest.sh      manifest writer and readers
lib/lint.sh          prompt file checks
conf/prompts.yaml    default names and lint limits
tests/run_tests.sh   smoke tests
```

## Caveats

- the yaml file is reference material; flags win
- lint is line oriented and does not parse front matter
- manifest versions stay at 1 until a rewrite lands

## Tests

```sh
bash tests/run_tests.sh
```
