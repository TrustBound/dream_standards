# Changelog

This file records each notable change to Dream Standards.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - Unreleased

### Added
- The text of the Dream Ecosystem Standards, `DREAM_ECOSYSTEM_STANDARDS.md`,
  also as a page of the docs.
- `create_dream_standards()`: the rule package `dream_standards` with five
  rules, each an error, each with a why from the text and a link to its
  rule in the text.
- `no_nested_case()`: `Lint.NoNestedCase` with `max_depth` 1, for rule 3.1.
- `no_error_discard()`: `Lint.NoErrorDiscard`, for rule 6.1.
- `no_module_prefix()`: `Naming.NoModulePrefix`, for rule 4.2.
- `dependency_levels()`: `Imports.DependencyLevels` with the four levels of
  the first table of rule 12.6.
- `forbidden_development_dependencies()`:
  `Imports.ForbiddenDevelopmentDependencies` with the five packages of the
  second table of rule 12.6.
- Tests that run each rule on each correct example of the text, and on each
  counterexample that the rule claims, and on six examples of the docs of
  the `dream` package.
- The guides "Check a package" and "A project of its own". They show the
  real output of a run with problems, a clean run and a run with the
  changes of a team. CI compares each output with the docs.
- The exact Git lines for Dream Quality and Dream Standards, until both
  are on Hex. A test and a script check that they name the commits that
  exist.
