#!/usr/bin/env sh
# Checks the Git lines that the docs give in place of `gleam add`, in
# test/snippets/git_dependencies.toml:
#
# - The line of Dream Quality is the same as in gleam.toml. A test also
#   checks this, in test/dream_standards/snippets_test.gleam.
# - The commit of Dream Standards is in the history of this checkout, so it
#   is a commit of this repository and not a commit that nobody pushed.
#
# It needs the full history: in CI, the checkout uses fetch-depth 0.
# Run it from the root of the repository:
#   sh .github/scripts/check-git-lines.sh
set -eu

lines=test/snippets/git_dependencies.toml

package_line=$(grep '^dream_quality = ' gleam.toml)
docs_line=$(grep '^dream_quality = ' "$lines")
if [ "$package_line" != "$docs_line" ]; then
  echo "$lines names another commit of Dream Quality than gleam.toml."
  exit 1
fi

commit=$(grep '^dream_standards = ' "$lines" | sed 's/.*ref = "\([0-9a-f]*\)".*/\1/')
if ! git merge-base --is-ancestor "$commit" HEAD 2> /dev/null; then
  echo "$lines names the commit $commit of Dream Standards. It is not in the history of this checkout."
  exit 1
fi
echo "The Git lines of the docs name commits that exist."
