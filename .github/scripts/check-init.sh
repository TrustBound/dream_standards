#!/usr/bin/env sh
# Starts a new package from this rule package, as the guide "Check a
# package" says, and runs its standards. It proves that
# `init --package=dream_standards` finds the package and writes a file that
# runs. The file is the same as the snippet in the docs.
#
# Run it from the root of the repository:
#   sh .github/scripts/check-init.sh
set -eu

root=$(pwd)
project="$root/build/init_check"
rm -rf "$project"
mkdir -p "$project/src"

# The new package uses this checkout of the rule package, and the same
# Dream Quality as this checkout.
quality=$(grep '^dream_quality = ' gleam.toml)
cat > "$project/gleam.toml" <<TOML
name = "init_check"
version = "1.0.0"

[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"

[dev-dependencies]
$quality
dream_standards = { path = "$root" }
TOML
printf 'pub fn get_greeting() -> String {\n  "Hello"\n}\n' > "$project/src/init_check.gleam"

cd "$project"
sh "$root/test/snippets/commands/start.sh"
cmp dev/our_standards.gleam "$root/test/snippets/our_standards.gleam"
