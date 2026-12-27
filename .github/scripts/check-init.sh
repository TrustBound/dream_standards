#!/usr/bin/env sh
# Starts a new package from this rule package, as the guide "Check a
# package" says, and compares each output with the file that the docs show:
#
# 1. The commands of test/snippets/commands/start.sh run.
#    `init --package=dream_standards` writes the same file as
#    test/snippets/our_standards.gleam, and the first run finds nothing.
# 2. With the two files of test/snippets/demo, the run reports both
#    problems and exits with code 1.
# 3. With the changes of a team, test/snippets/team_changes.gleam, the run
#    gives a warning and exits with code 0.
#
# It downloads the packages of the new package, so CI runs it. Run it from
# the root of the repository:
#   sh .github/scripts/check-init.sh
set -eu

root=$(pwd)
project="$root/build/shop"
rm -rf "$project"
mkdir -p "$project/src" "$project/test"

# The new package uses this checkout of the rule package, and the same
# Dream Quality as this checkout.
quality=$(grep '^dream_quality = ' gleam.toml)
cat > "$project/gleam.toml" <<TOML
name = "shop"
version = "1.0.0"

[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"

[dev-dependencies]
$quality
dream_standards = { path = "$root" }
TOML
# A module that meets the rules: a module doc, a doc comment with an
# example, and a test file of the same name.
cat > "$project/src/shop.gleam" <<'GLEAM'
//// The greeting of the package.

/// Gets the greeting of the package.
///
/// ```gleam
/// get_greeting()
/// // -> "Hello"
/// ```
pub fn get_greeting() -> String {
  "Hello"
}
GLEAM
printf 'pub fn main() -> Nil {\n  Nil\n}\n' > "$project/test/shop_test.gleam"

# The files that every Dream package has (12.4), with the shape of 10.2,
# 10.4 and 12.5, so that the outputs show the rules of the code.
mkdir -p "$project/docs/guides" "$project/releases" "$project/.github/workflows"
cat > "$project/README.md" <<'MD'
# Init Check

A package for the check of init.

## What is Init Check?

It greets you.

## Features

It has one function.

## A Quick Example

```gleam
get_greeting()
```

## Installation

```sh
gleam add shop
```

## Guides

[Greet](docs/guides/greet.md)

## Requirements

Gleam.

## About Dream

Init Check works on its own.

## Contributing

See CONTRIBUTING.md.

## License

Apache-2.0.
MD
cat > "$project/docs/guides/greet.md" <<'MD'
# Greet

- [Steps](#steps)

## Steps

```gleam
get_greeting()
```
MD
cat > "$project/releases/release-1.0.0.md" <<'MD'
# Init Check 1.0.0

## Key Highlights

The first release.

## What's New

A greeting.

## Testing

One test.

## Upgrading

Nothing to do.

## Documentation

The guide Greet.

## Community

Open an issue.
MD
cat > "$project/.gitignore" <<'IGNORE'
/build/
**/.env
**/.env.*
!**/.env.example
**/*.pem
**/*.key
**/*.p12
IGNORE
for file in LICENSE CHANGELOG.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md Makefile .github/workflows/ci.yml; do
  printf 'The %s of the package.\n' "$file" > "$project/$file"
done

cd "$project"

# The new package is a Git repository of its own on the branch main, as a
# package that `gleam new` makes. Else the rules of commits read the
# repository of this checkout, whose branches differ between a machine
# and CI.
git init -q -b main
git add -A
git -c user.name=check -c user.email=check@example.com commit -q -m "chore: start the package"

# Compares the output of one run with a file of the docs, and the exit code
# with the one that the docs say.
check_run() {
  expected_file=$1
  expected_code=$2
  set +e
  gleam run -m our_standards > output.txt 2> build.txt
  code=$?
  set -e
  if [ "$code" != "$expected_code" ]; then
    cat build.txt output.txt
    echo "Expected exit code $expected_code, got $code."
    exit 1
  fi
  # The baseline of this check holds the path line of Dream Standards, and
  # a package that adds the packages from Hex has no such line, so the
  # docs show no line for the baseline.
  grep -v -x "Baseline: 1 problem in 1 file" output.txt > shown.txt || true
  diff "$root/$expected_file" shown.txt
}

# The docs add Dream Standards from Hex. This check adds it with a
# path, to test the code of this checkout, so its last run reports that
# line and exits with 1. The check then accepts the line too. The cmp below
# and each later run check what the commands did.
# Keep dependency and compiler output private. Report only known failure
# categories, since a registry response can include request information.
report_phase() {
  echo "Package check: $1"
  for marker in "Resolving versions" "Downloading packages" "Compiling" \
    "Running dream_quality" "Running our_standards" "error: Dependency" \
    "error: File IO" "error: Unknown module" "error: Type mismatch" \
    "error: Hex" "error: HTTP" "unauthorized" "forbidden" "rate limit" \
    "Invalid authentication credentials" "Resource was not found" \
    "unexpected response was sent by Hex" "not authorized for this action" \
    "payload signature" "Unexpected version format" "version requirement format" \
    "expected checksum" "invalid gzip" "decode" "unexpected end" \
    "401" "403" "429" "500" "502" "503" "504" "timeout" "certificate"; do
    if grep -Fiq "$marker" "$2"; then
      echo "Observed marker: $marker"
    fi
  done
}
sh "$root/test/snippets/commands/start.sh" > "$root/build/start.log" 2>&1 || true
gleam run -m our_standards -- baseline record Imports.NoPathDependency \
  > "$root/build/baseline.log" 2>&1 || {
    code=$?
    report_phase start "$root/build/start.log"
    report_phase baseline "$root/build/baseline.log"
    exit "$code"
  }
cmp dev/our_standards.gleam "$root/test/snippets/our_standards.gleam"
check_run test/snippets/output/clean.txt 0

cp "$root/test/snippets/demo/price.gleam" src/price.gleam
cp "$root/test/snippets/demo/price_test.gleam" test/price_test.gleam
check_run test/snippets/output/problems.txt 1

cp "$root/test/snippets/team_changes.gleam" dev/our_standards.gleam
check_run test/snippets/output/team.txt 0
echo "The output of each run is the same as in the docs."
