# Contributing to Dream Standards

Dream Standards holds the text of the Dream Ecosystem Standards and the rules that prove it. The text and the rules must agree. So a change to a rule of the text and the change to its rule go into one pull request.

## Change the text

1. Change `DREAM_ECOSYSTEM_STANDARDS.md`.
2. If a rule of the package proves the rule that you change, change the rule too: its setting, its why or its link.
3. Run `gleam test`. The tests run each rule on each correct example of the text, and on each counterexample that the rule claims. A rule that reports a correct example is wrong, or the example is.
4. A new Gleam block changes the count of blocks in `test/dream_standards/examples_test.gleam`. Change the count, and say why in the commit message.

## Add a rule

A rule of this package turns on a general check of Dream Quality, with the settings, the why and the link of Dream. A check that another team can use goes into Dream Quality first.

1. When Dream Quality has the check, add a public function to `src/dream_standards.gleam` that gives the rule. Use `set_why` with one or two sentences from the text, and `set_link` with the heading of the rule in the text.
2. Add the rule to `create_dream_standards()`, in the order of the text.
3. Add tests to `test/dream_standards/`: the rule finds nothing in the correct examples of the text, and finds each counterexample that it claims.
4. Add the rule to the tables of the README and to `CHANGELOG.md`.

## Run the tests

1. Run `gleam test`.
2. Make sure that the line coverage is 100%. The test main fails the run below 100%.

The tests use [Dream Test](https://github.com/TrustBound/dream_test). Each test has the parts Arrange, Act and Assert, makes one assertion, and compares exact values. Each test is its own `it`, written out. A test name says what the rule does, not which function runs. Every assertion is a matcher, and a custom matcher goes in its own file in `test/matchers`. Test data goes in `test/fixtures`.

## Write the docs

Every code block in the README, the guides and the doc comments is a copy of a tested file. `gleam run -m dream_snippets` checks each block against its file. The text of the standards is not in the check: its blocks are the examples that the tests of the rules read.

1. Put the code in a file in `test/snippets`, and test it in `test/dream_standards/snippets_test.gleam`.
2. Put a heading directly above the block. End the heading with the "Tested snippet" badge, which links to the file at the release tag, for example `https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam`.
3. Give each fence a language.

## Before a commit

Run `make check`: the format check, the build with warnings as errors, the check for hidden types, the tests, the rules of the package on its own code, the snippet check and the docs build. CI also runs `make check-init`. It starts a new package from this one, runs the rules on the files of `test/snippets/demo`, and compares each output with its file in `test/snippets/output`. When a message of Dream Quality changes, put the new output in that file.

A commit message has the form `type(scope): reason`, a blank line, and then the sections `Why This Change Was Made`, `What Was Changed` and `Note to Future Engineer`. The types are `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `ci` and `chore`. The scope is the issue number, or the part of the project when there is no issue.
