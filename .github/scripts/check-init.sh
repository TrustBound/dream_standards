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
project="$root/build/init_check"
rm -rf "$project"
mkdir -p "$project/src" "$project/test"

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
# A module that meets the rules: a module doc, a doc comment with an
# example, and a test file of the same name.
cat > "$project/src/init_check.gleam" <<'GLEAM'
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
printf 'pub fn main() -> Nil {\n  Nil\n}\n' > "$project/test/init_check_test.gleam"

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
  diff "$root/$expected_file" output.txt
}

sh "$root/test/snippets/commands/start.sh" > /dev/null 2>&1
cmp dev/our_standards.gleam "$root/test/snippets/our_standards.gleam"
check_run test/snippets/output/clean.txt 0

cp "$root/test/snippets/demo/price.gleam" src/price.gleam
cp "$root/test/snippets/demo/price_test.gleam" test/price_test.gleam
check_run test/snippets/output/problems.txt 1

cp "$root/test/snippets/team_changes.gleam" dev/our_standards.gleam
check_run test/snippets/output/team.txt 0
echo "The output of each run is the same as in the docs."
