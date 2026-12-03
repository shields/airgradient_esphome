.PHONY: fonts lint test test-downstream

lint:
	uv lock --check

test: test-downstream
	@set -e; for config in airgradient-*.yaml; do \
		uv run --frozen esphome config "$$config" >/dev/null; \
	done

test-downstream:
	@tests/downstream.sh

fonts:
	uv run --frozen python scripts/prepare_display_font.py
