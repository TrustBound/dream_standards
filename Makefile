# dream_standards Makefile

.PHONY: build test format lint check-snippets check-hidden-types check-init check clean docs

# Run the tests with the line coverage gate (fails below 100%).
test:
	@gleam test

# Build the package, with every warning as an error
build:
	@gleam build --warnings-as-errors

# Format code
format:
	@gleam format src test dev

# Run the rules of the package on its own code
lint:
	@gleam run -m our_standards

# Check that no public item names a hidden type
check-hidden-types:
	@gleam export package-interface --out build/interface.json
	@sh .github/scripts/check-hidden-types.sh build/interface.json

# Start a new package from this rule package and run its standards. It
# downloads the packages of the new package, so CI runs it, and make check
# does not.
check-init:
	@sh .github/scripts/check-init.sh

# Check that every code block in the docs matches a tested snippet
check-snippets:
	@gleam run -m dream_snippets

# CI-style check: format check, build, the hidden types, tests, the rules
# on the package itself, the snippet check, and the docs
check:
	@gleam format --check src test dev
	@gleam build --warnings-as-errors
	@gleam export package-interface --out build/interface.json
	@sh .github/scripts/check-hidden-types.sh build/interface.json
	@gleam test
	@gleam run -m our_standards
	@gleam run -m dream_snippets
	@gleam docs build

# Build the documentation
docs:
	@gleam docs build

clean:
	@rm -rf build
	@gleam deps clean
