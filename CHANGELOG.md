# Changelog

This file records each notable change to Dream Standards.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.1] - Unreleased

### Changed

- Run the release checks on main in a separate verification job. The publishing job checks the tag and commit again and records the checksum returned by Hex.

### Added

- Check the shipping dependencies and shared errors of Dream Agent HTTP and Dream Agent Voice.

- Check the shipping dependencies and shared errors of Dream Access and Dream Agent.

- Record the tested dependency versions and the combination of minimum versions in the [compatibility report](COMPATIBILITY.md).

### Fixed

- Show runtime and development dependencies in separate sections in the [Rangefinder example](COMPATIBILITY_REPORT.md#recommended-gleamtoml).
- Detect assertions discarded after `require_match` and comparisons passed to `match_true` or `match_false`. The same rules still check Dream Test 3 assertions and Boolean matchers.

## [1.0.0] - 2026-12-20

### Added
- Each rule function of the package has the name of its rule, in snake
  case, as rule 4.1 names a function after the value that it gives:
  `banned_calls()`, `banned_words()`, `banned_first_words()`,
  `hidden_outside_internal()`, `part_order()`, `forbidden_imports()`,
  `readme_missing_section()`, `readme_extra_section()`,
  `empty_commit_section()`, `release_note_missing_section()`,
  `no_git_dependency()`, `no_path_dependency()`, `text_at_boundary()` and
  `branch_prefix()`. The rules `Modules.PartOrder`, `Imports.ForbiddenImports`,
  `Files.NecessaryFiles` and `Git.BranchPrefix` have the names that Dream
  Quality gives them.
- `listed_verb()`: `Naming.ListedVerb` for rule 4.1, with the verbs of the
  table of 4.1 (`print_` and `sort_` included), `*_to_*` for a conversion,
  and `Rule` as the type whose values hold their own name.
- Two steps of `Naming.CorrectVerb` for what `Naming.ListedVerb` leaves to
  a reader: the name of a value of a type on `named_types`, and a name of
  one word, with no parameter, or with a return type that the tool cannot
  read.
- The text of the Dream Ecosystem Standards, `DREAM_ECOSYSTEM_STANDARDS.md`,
  also as a page of the docs.
- `create_dream_standards()`: the rule package `dream_standards` with 100
  rules in the order of the text: 71 that Dream Quality proves and 29 checks
  that a reader does, each an error, each with a link to its
  rule in the text, and each but `Modules.PartOrder` and
  `Git.BlankLineAfterTitle` with a why from the text.
- The rules that read types: `no_function_result()`, `no_text_error()`,
  `no_nil_error()`, `shared_error()` and `no_hidden_type()`, for rules 3.5,
  6.2, 6.3 and 7.4.
- The rules of docs, files and Git: `readme_missing_section()`,
  `readme_extra_section()`, `readme_section_order()`, `fence_language()`,
  `guide_contents()`, `release_note_missing_section()`, `necessary_files()`,
  `branch_prefix()`, `pull_request_label()`, `no_git_dependency()`,
  `no_path_dependency()`, `hidden_outside_internal()`,
  `no_get_from_storage()` and `no_anonymous_fun()`.
- The checks of a reader for the items of section 14 that no rule proves in
  full, and `correct_labels()` for 12.3. Each has its steps.
- The README lists each other rule of Dream Quality with the reason that
  the package leaves it out, and a test fails when a rule of Dream Quality
  is on neither list.
- `bool_prefix()`: `Functions.BoolPrefix`, an `is_` or `has_` function
  gives a `Bool`, for rule 4.1. `client_place()`: `Functions.ClientPlace`, a
  connection, a client or a server is the last plain argument, for rule 8.2.
- `arrange_act_assert()`: `Tests.ArrangeActAssert`, each test has the lines
  `// Arrange`, `// Act` and `// Assert` in order, each with a statement
  under it, for rule 9.2. `// Arrange` is optional, and no line joins two
  sections, so Act and Assert are never in one pipe.
- `closure_exception()`: `Functions.ClosureException`, the check of a
  reader for rule 3.2: a closure in `src` is one of the three exceptions.
  `Lint.NoAnonymousLogic` does not report a body of one call that uses a
  name from outside the function.
- The text of 9.2: Arrange is optional, Act names its result with `let`,
  and Assert makes one assertion on that name. `written_out()` and
  `no_lost_assertion()` take their why from the new text.
- `forbidden_files()` and `forbidden_files_ignored()`: no file that holds a
  secret is in Git, and `.gitignore` names those files, for rule 12.4.
  `Files.NecessaryFiles` asks for `.gitignore`.
- `branch_prefix()` allows `release/` beside `feature/` and `fix/`, because
  Dream works on a branch for each release.
- `look_for_existing()`: `Functions.LookForExisting`, the check of rule 2.3
  that a reader does: a new function does a job that no function does yet.
  Two bodies that are the same can state two facts, so no rule reports
  them.
- `reason_in_why()`, `title_names_subject()` and `humor_in_note()`: the
  three checks of rule 12.1 that a reader does, `Git.ReasonInWhy`,
  `Git.TitleNamesSubject` and `Git.HumorInNote`, with their steps.
- `no_nested_case()`: `Lint.NoNestedCase` with `max_depth` 1, for rule 3.1.
- `no_error_discard()`: `Lint.NoErrorDiscard`, for rule 6.1.
- The rules that read types: `no_dropped_error()`, `Lint.NoDroppedError`
  for rule 6.1, and `no_inspected_error()`, `Lint.NoInspectedError` for
  rule 6.4.
- The package's own standards keep the page of its rules in `STANDARDS.md`,
  and its section for agents in `AGENTS.md`.
- The rules of commit messages, for rule 12.1: `commit_title()`,
  `Git.CommitTitle` with the nine types and a scope in each title, and
  the guidance that the title names the main subject of the commit;
  `commit_sections()`, `Git.CommitSections` with the three headings and
  the guidance of 12.1 for each; `commit_section_order()`,
  `Git.CommitSectionOrder`; `empty_commit_section()`,
  `Git.EmptyCommitSection`; `text_before_sections()`,
  `Git.TextBeforeSections`; and `blank_line_after_title()`,
  `Git.BlankLineAfterTitle`. The four rules of the sections share one
  template.
- A test that Dream Quality, at level 1, does not ship with Dream
  Snippets.
- `no_module_prefix()`: `Naming.NoModulePrefix`, for rule 4.2.
- `dependency_levels()`: `Imports.DependencyLevels` with the four levels of
  the first table of rule 12.6.
- `forbidden_development_dependencies()`:
  `Imports.ForbiddenDevelopmentDependencies` with the five packages of the
  second table of rule 12.6.
- The rules of code: `banned_calls()` (2.2), `no_paired_options()`
  (2.4), `no_anonymous_logic()` and `no_kept_capture()` (3.2), `few_paths()` with `max_paths` 2 (3.3),
  `no_hidden_unused_parameter()` (3.6), and `no_panic()`, `no_let_assert()`,
  `no_assert()`, `no_todo()` and `no_echo()` for `src` (3.7).
- The rules of names: `no_property_without_get()` (4.2), `banned_words()`
  (4.3) and `banned_first_words()` with `do` and `manage` (4.8).
- The rules of imports and modules: `no_needless_qualification()` (5.1),
  `no_module_and_folder()` (5.3), `internal_folders()` (5.4) and
  `part_order()` (5.5).
- The rules of the API: `no_fixed_option()` (8.3) and `no_fixed_text()`
  (8.8).
- `no_internal_attribute()`: `Api.NoInternalAttribute`, `@internal` is
  only for a function or a constant that must stay in the module of an
  opaque type, for rules 5.4 and 7.5. No Dream package calls the
  `@internal` code of another package, so the rule also reports an item
  that can move under `internal/`, and one that only tests use.
- `no_hidden_code()`: `Tests.NoHiddenCode`, a test uses no `@internal`
  item and calls no hidden module or Erlang file with `@external`, for
  rule 9.1.
- The table of rule 4.1 has eleven more verbs: `find_`, `compare_`, `trim_`,
  `count_`, `delete_`, `omit_`, `split_`, `join_`, `copy_`, `apply_` and
  `require_`, and the row `{rule}`. Rule 4.1 also says when a function can
  have the name of the value that it gives. Two checks of a reader go with
  it: `plural_noun()`, `Naming.PluralNoun`, the noun of a function is
  plural when it gives more than one item, and
  `value_name_only_makes()`, `Naming.ValueNameOnlyMakes`, a function named
  as its value only makes the value.
- The rules of tests: `forbidden_imports()` (9.1),
  `no_lost_assertion()` (9.2), `no_compared_bool()` (9.4),
  `one_matcher_per_file()` (9.5) and `test_file_for_module()` (9.6).
- The rules of doc comments, for rule 10.1: `module_doc()`,
  `function_doc()`, `type_doc()`, `constructor_doc()`, `constant_doc()` and
  `function_example()`.
- Tests that run each rule on each correct example of the text, and on each
  counterexample that the rule claims. The rules of `todo`, doc comments
  and test files do not run on the correct examples, because the examples
  leave those out on purpose. The rules of 3.1, 4.2 and 6.1 also run on six
  examples of the docs of the `dream` package.
- The guides "Check a package" and "A project of its own". They show the
  real output of a run with problems, a clean run and a run with the
  changes of a team. CI compares each output with the docs.
