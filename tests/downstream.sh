#!/bin/sh
# Fork-only. Config paths resolve against the main config's directory, so
# root-relative paths only work from the repo root; downstream repos fail.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "$root/tests/downstream.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

for config in "$root"/airgradient-*.yaml; do
	sed -e '/package_import_url/!s|github://MallocArray/airgradient_esphome/|!include ../../|' \
		-e 's|!include packages/|!include ../../packages/|' \
		"$config" >"$work/$(basename "$config")"
	if grep -v package_import_url "$work/$(basename "$config")" | grep -q 'github://'; then
		echo "$(basename "$config"): github:// reference left after rewriting" >&2
		exit 1
	fi
	(cd "$root" && uv run --frozen esphome config "$work/$(basename "$config")") >"$work/out" 2>&1 || {
		cat "$work/out"
		exit 1
	}
done
