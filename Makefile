.PHONY: help install dev dev-store release release-store run-release run-release-store test test-frontend test-e2e build check clean

APP_DIR := app

# The Mac App Store channel (ADR-0011): `channel-mas` without the default features, and the frontend without the lens
# profile shader. The same flags as the "Store edition" CI job and scripts/lanes/build-sandboxed.sh.
STORE_FEATURES := --features channel-mas -- --no-default-features
RELEASE_APP := $(APP_DIR)/src-tauri/target/release/bundle/macos/Emulsion.app
# The sandboxed store build gets its own bundle ID, so its container is apart from every other build's.
MAS_BUNDLE_ID ?= dev.local.emulsion.mas
MAS_OUT ?= $(APP_DIR)/src-tauri/target/mas

help:
	@echo "Emulsion — available targets:"
	@echo "  make install       Install frontend dependencies (npm install)"
	@echo "  make dev           Start the app (Tauri dev window + Vite dev server), direct channel"
	@echo "  make dev-store     Same, Mac App Store channel (store features, not sandboxed)"
	@echo "  make release       Release bundle of the direct channel, with bundled models and helper"
	@echo "  make release-store Sandboxed, ad hoc signed release bundle of the store channel (macOS)"
	@echo "  make run-release / run-release-store   Open the bundle the matching target built"
	@echo "  make test          Run the Rust core test suite (cargo test --lib)"
	@echo "  make test-frontend Run the frontend unit test suite (vitest)"
	@echo "  make test-e2e      Run the WebdriverIO e2e suite against a real debug build"
	@echo "  make build         Production build (installer/bundle for this OS)"
	@echo "  make check         Svelte/TS type-check the frontend"
	@echo "  make clean         Remove build artifacts (node_modules, target/, build/)"

install:
	cd $(APP_DIR) && npm install

dev:
	cd $(APP_DIR) && npm run tauri dev

dev-store:
	cd $(APP_DIR) && VITE_LENS_PROFILES=off npm run tauri dev -- $(STORE_FEATURES)

release:
	cd $(APP_DIR) && npm run build:release

release-store:
	scripts/lanes/build-sandboxed.sh --channel mas --bundle-id $(MAS_BUNDLE_ID) --out $(MAS_OUT)

run-release:
	open $(RELEASE_APP)

run-release-store:
	open $(MAS_OUT)/$(MAS_BUNDLE_ID).app

test:
	cd $(APP_DIR)/src-tauri && cargo test --lib

test-frontend:
	cd $(APP_DIR) && npm test

test-e2e:
	cd $(APP_DIR) && npm run test:e2e

build:
	cd $(APP_DIR) && npm run tauri build

check:
	cd $(APP_DIR) && npm run check

clean:
	rm -rf $(APP_DIR)/node_modules $(APP_DIR)/build $(APP_DIR)/.svelte-kit $(APP_DIR)/src-tauri/target
