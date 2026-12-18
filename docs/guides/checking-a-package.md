# Check a package

This guide adds the rules of the Dream Ecosystem Standards to a Gleam package, runs them, and changes them for your team. At the end, each run of your package reports each place that breaks a rule that a machine can prove. A person checks the other rules from the checklist.

## Contents

- [Add the packages](#add-the-packages)
- [Write the standards with init](#write-the-standards-with-init-)
- [Read a report](#read-a-report)
- [Change a rule, or turn it off](#change-a-rule-or-turn-it-off)
- [Check the rest with the checklist](#check-the-rest-with-the-checklist)
- [Common pitfalls](#common-pitfalls)
- [Where to go next](#where-to-go-next)

## Add the packages

1. Open a terminal in the root of your package, where `gleam.toml` is.
2. Add Dream Quality and Dream Standards as development dependencies. Dream Quality runs the rules, and Dream Standards gives them:

```sh
gleam add --dev dream_quality dream_standards
```

Dream Standards 0.1.0 and Dream Quality 0.1.0 are not on Hex yet. Until they are, put these lines in `gleam.toml` in place of the command. Each one names one exact commit of its package. Then run `gleam deps download`.

### The packages from GitHub <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/git_dependencies.toml"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dev-dependencies]
dream_quality = { git = "https://github.com/TrustBound/dream_quality.git", ref = "6c9d56c26d2dcf2b7a6ceb69319b94c706196518" }
dream_standards = { git = "https://github.com/TrustBound/dream_standards.git", ref = "127eef14bb9737cafbf90a13d898d7568aa0cc8e" }
```

## Write the standards with init <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/commands/start.sh"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```sh
gleam run -m dream_quality -- init --package=dream_standards
gleam run -m our_standards
```

1. The first command writes `dev/our_standards.gleam`, with every rule of the package and the baseline `standards_baseline`, and `STANDARDS.md` and `AGENTS.md`, the rules for people and for agents.
2. The second command runs the rules on `src`, `test` and `dev`. It also writes `.github/pull_request_template.md`, with a box for each check that a reader does. `Checklist.MissingBox` and `Checklist.OpenBox` check those boxes in each pull request.

### The file that init writes <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_quality/command.{run_command}
import dream_quality/standards.{
  add_package, create_standards, set_agent_document, set_baseline, set_document,
}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_document("STANDARDS.md")
  |> set_baseline("standards_baseline")
  |> set_agent_document("AGENTS.md")
  |> run_command
}
```

`add_package` adds the 48 rules of the package: 44 that the tool proves, and 4 checks that a reader does, with their steps. Because of those 4, Dream Quality also runs `Checklist.MissingBox` and `Checklist.OpenBox` on the pull request. Dream Quality also runs its four rules of the `nolint` comments in each run.

### The rules of the package

Each rule is an error. Each function of `dream_standards` gives one rule, so that you can change it with `set_rule`.

| Rule of the text | Rule | Function | Setting |
| --- | --- | --- | --- |
| 2.2 | `Lint.BannedCalls` | `no_global_state()` | `calls`: `persistent_term:put`, `erlang:put`, `application:set_env`; only `src` |
| 2.3 | `Functions.LookForExisting` | `look_for_existing()` | A check of a reader, with 3 steps |
| 2.4 | `Types.NoPairedOptions` | `no_paired_options()` | None |
| 3.1 | `Lint.NoNestedCase` | `no_nested_case()` | `max_depth` 1 |
| 3.2 | `Lint.NoAnonymousLogic` | `no_anonymous_logic()` | Only `src` |
| 3.2 | `Lint.NoKeptCapture` | `no_kept_capture()` | Only `src` |
| 3.3 | `Functions.FewPaths` | `few_paths()` | `max_paths` 2 |
| 3.6 | `Lint.NoHiddenUnusedParameter` | `no_hidden_unused_parameter()` | None |
| 3.7 | `Lint.NoPanic` | `no_panic()` | Only `src` |
| 3.7 | `Lint.NoLetAssert` | `no_let_assert()` | Only `src` |
| 3.7 | `Lint.NoAssert` | `no_assert()` | Only `src` |
| 3.7 | `Lint.NoTodo` | `no_todo()` | Only `src` |
| 3.7 | `Lint.NoEcho` | `no_echo()` | Only `src` |
| 4.2 | `Naming.NoModulePrefix` | `no_module_prefix()` | None |
| 4.2 | `Naming.NoPropertyWithoutGet` | `no_property_without_get()` | None |
| 4.3 | `Naming.BannedWords` | `no_short_words()` | `words`: the twelve short forms of 4.3 |
| 4.8 | `Naming.BannedFirstWords` | `no_empty_verbs()` | `words`: `do`, `manage` |
| 5.1 | `Imports.NoNeedlessQualification` | `no_needless_qualification()` | None |
| 5.3 | `Modules.NoModuleAndFolder` | `no_module_and_folder()` | None |
| 5.4 | `Modules.InternalFolders` | `internal_folders()` | None |
| 5.5 | `Modules.Order` | `order_in_file()` | `order`: imports, types, public functions, private functions |
| 6.1 | `Lint.NoErrorDiscard` | `no_error_discard()` | None |
| 6.1 | `Lint.NoDroppedError` | `no_dropped_error()` | None |
| 6.4 | `Lint.NoInspectedError` | `no_inspected_error()` | None |
| 8.3 | `Functions.NoFixedOption` | `no_fixed_option()` | None |
| 8.8 | `Functions.NoFixedText` | `no_fixed_text()` | None |
| 9.1 | `Imports.Forbidden` | `no_hidden_imports_in_tests()` | `modules`: `*/internal`, `*/internal/**`; only `test` |
| 9.2 | `Tests.NoLostAssertion` | `no_lost_assertion()` | `assertions`: `or_fail_with` of Dream Test |
| 9.4 | `Tests.NoComparedBool` | `no_compared_bool()` | `matchers`: `be_true`, `be_false`; `steps`: `should` |
| 9.5 | `Tests.OneMatcherPerFile` | `one_matcher_per_file()` | `type_name`: `MatchResult` of Dream Test; only `test` |
| 9.6 | `Tests.TestFileForModule` | `test_file_for_module()` | None |
| 10.1 | `Docs.ModuleDoc` | `module_doc()` | None |
| 10.1 | `Docs.FunctionDoc` | `function_doc()` | None |
| 10.1 | `Docs.TypeDoc` | `type_doc()` | None |
| 10.1 | `Docs.ConstructorDoc` | `constructor_doc()` | None |
| 10.1 | `Docs.ConstantDoc` | `constant_doc()` | None |
| 10.1 | `Docs.FunctionExample` | `function_example()` | None |
| 12.1 | `Git.CommitTitle` | `commit_title()` | The nine types, and a scope in each title |
| 12.1 | `Git.CommitSections` | `commit_sections()` | The three headings, each with the guidance of 12.1 |
| 12.1 | `Git.CommitSectionOrder` | `commit_section_order()` | The three headings, in the order of the text |
| 12.1 | `Git.EmptyCommitSection` | `empty_commit_sections()` | The three headings |
| 12.1 | `Git.TextBeforeSections` | `text_before_sections()` | The three headings |
| 12.1 | `Git.BlankLineAfterTitle` | `blank_line_after_title()` | None |
| 12.1 | `Git.ReasonInWhy` | `reason_in_why()` | A check of a reader, with 2 steps |
| 12.1 | `Git.TitleNamesSubject` | `title_names_subject()` | A check of a reader, with 3 steps |
| 12.1 | `Git.HumorInNote` | `humor_in_note()` | A check of a reader, with 3 steps |
| 12.6 | `Imports.DependencyLevels` | `dependency_levels()` | The four levels of 12.6 |
| 12.6 | `Imports.ForbiddenDevelopmentDependencies` | `forbidden_development_dependencies()` | The second table of 12.6 |

## Read a report

This section runs the rules on a small package with two files. The function has a nested `case`, so it breaks two rules: the nested `case`, and the most paths of a function. The test drops a reason.

### A function with a nested case <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/demo/price.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
//// Prices as text for people.

/// The currency of a price.
pub type Currency {
  /// The euro.
  Euro
  /// The US dollar.
  Dollar
}

/// Formats a price in cents as text for people.
///
/// ```gleam
/// import price.{Euro, format_price}
///
/// format_price(-100, Euro)
/// // -> "minus euro"
/// ```
pub fn format_price(cents: Int, currency: Currency) -> String {
  case currency {
    Euro ->
      case cents < 0 {
        True -> "minus euro"
        False -> "euro"
      }
    Dollar -> "dollar"
  }
}
```

### A test that drops a reason <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/demo/price_test.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import gleam/int.{parse}

pub fn parse_cents_test() -> Int {
  case parse("12") {
    Ok(cents) -> cents
    Error(_) -> 0
  }
}
```

### A report with problems <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/problems.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Functions.FewPaths, 1 error
  A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.
src/price.gleam:19:1: [Functions.FewPaths] format_price has 3 paths and does more than route, the most is 2: move the case at line 20 into a function of its own

Lint.NoErrorDiscard, 1 error
  The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.
test/price_test.gleam:6:5: [Lint.NoErrorDiscard] This pattern drops the reason. Name it and use it. If there is no reason, write `Error(Nil)`.

Lint.NoNestedCase, 1 error
  Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.
src/price.gleam:22:7: [Lint.NoNestedCase] case nested inside case, factor it into a helper

3 problems. STANDARDS.md is up to date. AGENTS.md is up to date. .github/pull_request_template.md is up to date. standards_baseline was not written, because the run found a problem that it does not have.
```

1. Each rule has a group. The first line of a group names the rule and the count.
2. The next line is the why of the rule, from the text of the standards.
3. Then each problem has one line: the file, the line, the column, the rule and what to do.
4. The last line gives the count of all problems, and the files that the run keeps up to date. A run with a problem that the baseline does not have leaves `standards_baseline` as it is. To accept the problems that a rule finds now, run `gleam run -m our_standards -- baseline record Lint.NoNestedCase`, with the name of the rule.

One change repairs the first two problems: move the inner `case` into a function of its own. An error makes the run exit with code 1, so CI fails. To see the why and the link of a rule again, run `gleam run -m our_standards -- explain Lint.NoNestedCase`.

When the rules find nothing, the run prints one line and exits with code 0.

### A clean run <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/clean.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
No problems. STANDARDS.md is up to date. AGENTS.md is up to date. .github/pull_request_template.md is up to date. standards_baseline is up to date.
```

## Change a rule, or turn it off

Nothing in the package is locked. Give `set_rule` your form of a rule.

### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_quality.{set_exclude, set_severity}
import dream_quality/command.{run_command}
import dream_quality/severity.{Off, Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_agent_document,
  set_baseline, set_document, set_rule,
}
import dream_standards.{
  create_dream_standards, dependency_levels, few_paths,
  forbidden_development_dependencies, no_error_discard, no_module_prefix,
  no_nested_case,
}

pub fn main() -> Nil {
  run_command(get_standards())
}

/// The standards of a team outside Dream: a nested case and a function with
/// many paths are warnings, the tests can drop a reason, and the rules about
/// names and Dream packages are off.
pub fn get_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_nested_case() |> set_severity(Warn))
  |> set_rule(few_paths() |> set_severity(Warn))
  |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
  |> set_rule(no_module_prefix() |> set_severity(Off))
  |> set_rule(dependency_levels() |> set_severity(Off))
  |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
  |> set_document("STANDARDS.md")
  |> set_baseline("standards_baseline")
  |> set_agent_document("AGENTS.md")
}
```

### The run with the changes of the team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/team.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Functions.FewPaths, 1 warning
  A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.
src/price.gleam:19:1: [Functions.FewPaths] format_price has 3 paths and does more than route, the most is 2: move the case at line 20 into a function of its own

Lint.NoNestedCase, 1 warning
  Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.
src/price.gleam:22:7: [Lint.NoNestedCase] case nested inside case, factor it into a helper

Changed: Lint.NoNestedCase (severity: error -> warn), Functions.FewPaths (severity: error -> warn), Lint.NoErrorDiscard (exclude: none -> test/**)
Off: Naming.NoModulePrefix, Imports.DependencyLevels, Imports.ForbiddenDevelopmentDependencies
2 problems. STANDARDS.md was updated. AGENTS.md was updated. .github/pull_request_template.md is up to date. standards_baseline was not written, because the run found a problem that it does not have.
```

1. `no_nested_case() |> set_severity(Warn)` and `few_paths() |> set_severity(Warn)` make the two rules warnings. A warning does not fail CI.
2. `no_error_discard() |> set_exclude(["test/**"])` leaves out the tests.
3. `set_severity(Off)` turns a rule off.

Each run shows what you changed, on the `Changed:` line, and the rules that are off, on the `Off:` line. So a reader of the report knows that your rules differ from the text.

## Check the rest with the checklist

The 44 rules that the tool proves cover only a part of the standards. The text says what a review checks: [section 14, the review checklist](../../DREAM_ECOSYSTEM_STANDARDS.md#14-review-checklist). A person, or a coding agent, goes through it for each change.

The rules also prove only a part of some rules:

- **2.2:** the rule knows three calls that keep global state. A person checks other global state and hidden registration.
- **2.3:** no rule of the tool. Two functions with the same body can state two different facts, such as two defaults that are both `10`, so `Lint.NoCopiedFunction` of Dream Quality is not in the package. `Functions.LookForExisting` puts it on the checklist: a person checks that a new function does not do the job of one that exists.
- **3.3:** the rule counts the paths of a function. The text gives no limit for the length of a function, so a person checks a function of more than 40 lines.
- **4.2:** the rules report a public function that starts with the module name, and a public function named `{type}_{field}` that only reads that field. A person checks each other property reader.
- **4.3:** the rule knows the twelve short forms of the table. A person checks other short forms.
- **4.8:** the rule knows `do` and `manage`. `process` is also a noun, as in `process_to_text`, so a person checks it, and other verbs that say nothing.
- **6.1:** `Lint.NoErrorDiscard` reports `Error(_)` in a `case` directly on a call. `Lint.NoDroppedError` reads types: it reports a function of `gleam/result` or `gleam/option` that drops the error of a direct call to a function of the package, when the type of the error is known. A person checks a reason that the code drops in another way.
- **6.4:** `Lint.NoInspectedError` reads types: it reports `string.inspect` on the error of a direct call to a function of the package, when the type of the error is known. A person checks each other place where an error becomes text, and the files of a system boundary leave the rule out with `set_exclude`.
- **12.1:** the rules read the messages of the commits of a branch: the form of the title, the three headings in their order, a line of text in each section, no text before the first section, and the empty line after the title. The three checks of a reader, `Git.ReasonInWhy`, `Git.TitleNamesSubject` and `Git.HumorInNote`, are items of the checklist: the text under `## Why This Change Was Made` gives the reason, the title names the main subject and is true, and a joke is only in the note and never about a person, a project or a tool. Run `git config commit.cleanup scissors` once, or Git drops each line that starts with `#` from a message that you write in the editor.
- **12.6:** the rules know only the packages of the tables. A person checks that each new Dream package has its place in the tables, and that each of the five packages has its project of its own.

## Common pitfalls

- **Only `dream_standards` in `gleam.toml`.** The file that `init` writes imports Dream Quality too, so add both packages.
- **`test/**` in a package with no tests.** A pattern of your team that matches no file gives a diagnostic, and the run is not complete. Leave out the `set_exclude`, or add tests.
- **A rule of 12.6 that finds nothing in your package.** It reports only the Dream packages of its tables. An app, or a package outside Dream, gets no report from it. That is correct.
- **A rule with the same name as a rule of the package.** Use `set_rule` to change a rule of the package. `add_rule` with the same name stops the run with exit code 2.
- **Dream Errors, Dream Test, Dream Snippets, Dream Quality or Dream Quality Matchers.** These five do not take the tools as development dependencies. Read [A project of its own](own-project.md).

## Where to go next

- [A project of its own](own-project.md): check one of the five packages of 12.6 from a small project next to its code.
- [The Dream Ecosystem Standards](../../DREAM_ECOSYSTEM_STANDARDS.md): the full text.
- [Make a rule package](https://github.com/TrustBound/dream_quality/blob/main/docs/guides/rule-packages.md), in the docs of Dream Quality: write a rule package of your own team.
