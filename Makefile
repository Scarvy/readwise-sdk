# Commands for every SDK in this repository. Run `make` to list them.
#
# To add a language, add it to LANGUAGES and write its setup, generate, format,
# lint, test and build commands below.

LANGUAGES := typescript
# The Swift SDK supports only Apple platforms.
ifeq ($(shell uname),Darwin)
LANGUAGES += swift
endif

# Use the tool versions in mise.toml, even if mise is not active in your shell.
# Make on macOS ignores this PATH for simple commands unless SHELL is not a plain shell.
SHELL := /usr/bin/env bash
export PATH := $(shell mise bin-paths 2>/dev/null | tr '\n' ':')$(PATH)

NPM := npm --prefix packages/typescript
SWIFT_FILES := packages/swift Package.swift

.DEFAULT_GOAL := help
COMMANDS := setup generate format lint test build check
.PHONY: help update-spec clean $(COMMANDS) \
  $(foreach command,$(COMMANDS),$(LANGUAGES:%=$(command)-%))

help: ## List the commands
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "  make %-13s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo
	@echo "For one language, add its name: make test-typescript"
	@echo "Languages: $(LANGUAGES)"

setup: ## Install the tools and packages
	git submodule update --init
	mise install
	$(MAKE) $(LANGUAGES:%=setup-%)

update-spec: ## Get the latest readwise-openapi and generate the types
	git submodule update --remote spec
	$(MAKE) generate

generate: $(LANGUAGES:%=generate-%) ## Generate the types from the spec
format: $(LANGUAGES:%=format-%) ## Format the code
lint: $(LANGUAGES:%=lint-%) ## Check the format, style and types
test: $(LANGUAGES:%=test-%) ## Run the tests
build: $(LANGUAGES:%=build-%) ## Build the packages
check: $(LANGUAGES:%=check-%) ## Run lint, test and build

$(LANGUAGES:%=check-%): check-%: lint-% test-% build-%

clean: ## Delete build output and installed packages
	rm -rf .build packages/typescript/dist packages/typescript/node_modules

# TypeScript
setup-typescript:
	$(NPM) ci
generate-typescript:
	$(NPM) run generate
format-typescript:
	$(NPM) run format
lint-typescript:
	$(NPM) run lint
test-typescript:
	$(NPM) test
build-typescript:
	$(NPM) run build

# Swift
setup-swift:
	swift package resolve
generate-swift:
	uv run packages/swift/Scripts/generate.py
format-swift:
	swift format --in-place --recursive $(SWIFT_FILES)
lint-swift:
	swift format lint --strict --recursive $(SWIFT_FILES)
	swiftlint lint --strict --quiet
test-swift:
	swift test
build-swift:
	swift build
