#!/bin/sh
# Fork-only. Config paths resolve against the main config's directory, so
# root-relative paths only work from the repo root; downstream repos fail.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "$root/tests/downstream.XXXXXX")
trap 'rm -rf "$work"' EXIT

for config in "$root"/airgradient-*.yaml; do
	sed -e '/package_import_url/!s|github://MallocArray/airgradient_esphome/|!include ../../|' \
		-e 's|!include packages/|!include ../../packages/|' \
		"$config" >"$work/$(basename "$config")"
	(cd "$root" && uv run --frozen esphome config "$work/$(basename "$config")") >"$work/out" 2>&1 || {
		cat "$work/out"
		exit 1
	}
done
