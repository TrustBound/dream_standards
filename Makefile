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

# Start a new package from this rule package, run its standards, and
# compare each output with the file that the docs show. It needs the
# network at each run: the new package has no manifest, so Gleam resolves
# its dependencies on Hex again.
check-init:
	@sh .github/scripts/check-init.sh

# Check that every code block in the docs matches a tested snippet
check-snippets:
	@gleam run -m dream_snippets

# The steps of CI, in its order: format check, build, the hidden types,
# tests, the rules on the package itself, a new package started from this
# one, the snippet check and the docs. Keep this list and
# .github/workflows/ci.yml the same.
check:
	@gleam format --check src test dev
	@gleam build --warnings-as-errors
	@gleam export package-interface --out build/interface.json
	@sh .github/scripts/check-hidden-types.sh build/interface.json
	@gleam test
	@gleam run -m our_standards
	@sh .github/scripts/check-init.sh
	@gleam run -m dream_snippets
	@gleam docs build

# Build the documentation
docs:
	@gleam docs build

clean:
	@rm -rf build
	@gleam deps clean
