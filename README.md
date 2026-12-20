<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>The Dream Ecosystem Standards, checked by Dream Quality.</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream_standards"><img src="https://img.shields.io/hexpm/v/dream_standards" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream_standards/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream_standards?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream_standards"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream_standards/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/TrustBound/dream_standards/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://github.com/TrustBound/dream_standards/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

## What is Dream Standards?

Every Dream package follows one set of standards, and a review must find each place that breaks one. A person can miss a nested match or a lost error reason, and nobody wants to find it again in the next review. Dream Standards gives you the rules of those standards that a machine can prove. Add it to a package, and each run names the file, the line and the rule of each problem.

It also holds the full text of the standards, with a checklist for the rules that only a person can check. Each rule links to its part of the text and says why the rule exists.

Dream uses these rules for its own packages. Your team decides which of them it wants: you can change each rule or turn it off.

## Features

### The rules that a machine checks

[The guide](docs/guides/checking-a-package.md) adds the rules to a package and runs them.

| Feature | What you get |
| --- | --- |
| 🪆 **No `case` inside a `case`** | `Lint.NoNestedCase` reports each inner `case`, for rule 3.1. |
| 🔎 **No dropped error reason** | `Lint.NoErrorDiscard` reports `Error(_)` in a `case` directly on a call, for rule 6.1. |
| 🧷 **Errors stay typed** | `Lint.NoDroppedError` reports a function of `gleam/result` or `gleam/option` that drops an error of a known type, for rule 6.1, and `Lint.NoInspectedError` reports `string.inspect` on it, for rule 6.4. Both read types. |
| 🏷️ **No module name in a function name** | `Naming.NoModulePrefix` reports a public function in `src` that starts with the name of its module, for rule 4.2. |
| 🪜 **Dependencies point down** | `Imports.DependencyLevels` reports a Dream package that depends on a Dream package at its own level or above, for rule 12.6. |
| 📝 **A commit message says why** | `Git.CommitTitle`, `Git.CommitSections`, `Git.CommitSectionOrder`, `Git.EmptyCommitSection`, `Git.TextBeforeSections` and `Git.BlankLineAfterTitle` check the title with its type and scope, the three headings in their order with text in each and none before them, and the empty line after the title, for rule 12.1. `Git.ReasonInWhy`, `Git.TitleNamesSubject` and `Git.HumorInNote` put the rest of 12.1 on the checklist, with steps for a reader. |
| 🧰 **The tools in a project of their own** | `Imports.ForbiddenDevelopmentDependencies` reports the five packages of rule 12.6 that use the tools that must check them from outside. |
| 💥 **No crash in `src`** | `Lint.NoPanic`, `Lint.NoLetAssert`, `Lint.NoAssert`, `Lint.NoTodo` and `Lint.NoEcho`, one rule each, for rule 3.7. |
| 🧩 **One job for each function** | `Functions.FewPaths` reports a function that does work and has more than two paths, for rule 3.3. No closure in `src` and no hidden unused parameter, for rules 3.2 and 3.6. |
| 🧱 **Simple, explicit types and calls** | No global state, no options that go together, a connection, a client or a server as the last plain argument, no fixed option and no fixed text, for rules 2.2, 2.4, 8.2, 8.3 and 8.8. `Functions.LookForExisting` puts rule 2.3 on the checklist: a new function does a job that no function does yet. |
| 🔤 **Names** | `is_` and `has_` give a `Bool`, `get_` for a property, no short form of the table of 4.3, and no verb that says nothing, for rules 4.1, 4.2, 4.3 and 4.8. |
| 📦 **Imports and modules** | No needless module name, no module that is also a folder, hidden modules in folders, `@internal` only for opaque types, and the order of a file, for rules 5.1, 5.3, 5.4, 5.5 and 7.5. |
| 🧪 **Tests** | No test of hidden code or `@internal` items, no lost assertion, the lines `// Arrange`, `// Act` and `// Assert` in order, no compared `Bool`, one matcher in each file, and a test file for each module, for rules 9.1, 9.2, 9.4, 9.5 and 9.6. |
| 📝 **Doc comments** | A doc comment on each module, public function, type, constructor and constant, and an example for each function, for rule 10.1. |
| 🔣 **Types of the public API** | `Api.NoFunctionResult`, `Api.NoTextError`, `Api.NoNilError`, `Api.SharedError` and `Api.NoHiddenType` read the types of the public API, for rules 3.5, 6.2, 6.3 and 7.4. |
| 📚 **The shape of the docs** | `Docs.ReadmeMissingSection`, `Docs.ReadmeExtraSection` and `Docs.ReadmeSectionOrder` check the sections of 10.2. `Docs.FenceLanguage`, `Docs.GuideContents` and `Docs.ReleaseNoteMissingSection` check 10.3, 10.4 and 12.5. |
| 🗂️ **Files, branches and dependencies** | `Files.NecessaryFiles`, `Git.ForbiddenFiles` and `Git.ForbiddenFilesIgnored` for 12.4, `Git.BranchPrefix` and `Git.PullRequestLabel` for 12.3, `Imports.NoGitDependency` and `Imports.NoPathDependency` for 12.5, `Modules.HiddenOutsideInternal` for 5.4, `Naming.NoGetFromStorage` for 4.1 and `Erlang.NoAnonymousFun` for 11. |
| 💡 **A why and a link** | Each rule says why it exists, in the words of the text, and links to its rule in the text. |

### What a person checks

[The text of the standards](DREAM_ECOSYSTEM_STANDARDS.md) has all 67 rules.

| Feature | What you get |
| --- | --- |
| 📖 **The full text** | Each rule with why it exists, a counterexample and a correct example, also as a page of the docs. |
| ✅ **A checklist** | 29 checks of a reader: the items of section 14 that no rule proves in full, and the parts of 2.3, 3.2, 4.1, 12.1 and 12.3 that no rule proves. Each has its steps, what is good and the fix. Each run keeps a box for each one in `.github/pull_request_template.md`, and `Checklist.OpenBox` asks for a tick. |
| 🧪 **Rules that agree with the text** | The tests run each rule on each correct example of the text, and the rule finds nothing. The rules of `todo`, doc comments and test files are not run there, because the examples leave those out on purpose. The tests also run a rule on each counterexample that it claims, and the rule finds it. |

### The other rules of Dream Quality

[The guide](docs/guides/checking-a-package.md#the-rules-of-the-package) lists the rules that the package turns on. A rule of Dream Quality that is not there is on this list, with the reason. A test fails when a rule of Dream Quality is on neither list.

| Feature | What you get |
| --- | --- |
| `Checklist.MissingBox` | On by itself: Dream Quality runs it because the package has checks of a reader. |
| `Checklist.OpenBox` | On by itself: Dream Quality runs it because the package has checks of a reader. |
| `Docs.GuideExample` | Off: 10.4 asks for working code early, not for Gleam code, so a guide of shell commands meets the text. |
| `Docs.LinkTarget` | Off: no rule of the text asks that a relative link names a file. |
| `Docs.LinkText` | Off: the text has no list of link texts. |
| `Files.MaxFileLines` | Off: 5.3 splits a module by responsibility, never by length. |
| `Functions.WrittenReturnType` | Off: the text has no sentence that asks for a written return type. `Functions.BoolPrefix` asks it of each `is_` and `has_` function. |
| `Functions.FewParameters` | Off: 3.4 asks for a second look at three or more parameters, not for a limit. |
| `Functions.MaxFunctionLines` | Off: the text gives no limit for the length of a function. |
| `Git.BodyLineLength` | Off: 12.1 gives no length for a line of the body. |
| `Git.BreakingChangeFooter` | Off: 12.1 marks a breaking change with `!` in the title, and asks for no footer. |
| `Git.RequiredFooter` | Off: 12.1 asks for no footer. |
| `Git.TitleEnd` | Off: 12.1 bans no sign at the end of a title. |
| `Git.TitleLength` | Off: 12.1 gives no length for a title. |
| `Git.TitlePattern` | Off: `commit_title()` checks the form of 12.1, with its nine types and a scope. |
| `Imports.AllowedDependencies` | Off: the text has no list of allowed packages. `dependency_levels()` checks 12.6. |
| `Lint.NoCopiedFunction` | Off: two bodies that are the same can state two different facts, at any size. `look_for_existing()` is the check of a reader for 2.3. |
| `Naming.MaxNameWords` | Off: 4.4 gives no number of words. |
| `Types.MaxBoolFields` | Off: 2.4 and 8.10 give no number of `Bool` fields. |

### Your team decides

[The guide](docs/guides/checking-a-package.md#change-a-rule-or-turn-it-off) changes three rules and turns three off.

| Feature | What you get |
| --- | --- |
| ⚙️ **Change a rule** | Make a rule a warning, or leave out some files, with `set_rule`. |
| 🔕 **Turn a rule off** | Set the severity of a rule to `Off`. Each run shows what you changed. |
| 🧭 **Packages outside Dream** | The two rules of 12.6 know only the Dream packages of the tables in the text. Any other package gets no report from them. |

## A Quick Example

### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#write-the-standards-with-init-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
import dream_quality/command.{run_command_line}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_agent_document,
  set_baseline, set_document,
}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  run_command_line(create_shop_standards())
}

/// The standards of the package, for `main`.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_document("STANDARDS.md")
  |> set_baseline("standards_baseline")
  |> set_agent_document("AGENTS.md")
}
```

`init` writes this file to `dev/our_standards.gleam`, and writes `STANDARDS.md` and `AGENTS.md`. Run it with `gleam run -m our_standards`. Each run keeps the rules in the two files up to date. It also keeps `.github/pull_request_template.md` up to date, with a box for each check that a reader does. A full run with no problem outside the baseline writes the baseline into `standards_baseline/`. Commit that folder with your code.

### What a report shows <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/problems.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#a-report-with-problems-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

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

Baseline: 2 problems in 1 file
3 problems. STANDARDS.md is up to date. AGENTS.md is up to date. .github/pull_request_template.md is up to date. standards_baseline was not written, because the run found a problem that it does not have.
```

Each rule has a group. The first line names the rule and the count. The second line says why the rule exists, in the words of the standards. Then each problem has one line: the file, the line, the column, the rule and what to do. An error makes the command exit with code 1, so CI fails.

### What you see when it finds nothing <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/clean.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#a-clean-run-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```text
Baseline: 2 problems in 1 file
No problems. STANDARDS.md is up to date. AGENTS.md is up to date. .github/pull_request_template.md is up to date. standards_baseline is up to date.
```

### Change a rule, or turn it off <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#the-changes-of-a-team-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
import dream_quality.{set_exclude, set_severity}
import dream_quality/command.{run_command_line}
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
  run_command_line(create_shop_standards())
}

/// The standards of a team outside Dream: a nested case and a function with
/// many paths are warnings, the tests can drop a reason, and the rules about
/// names and Dream packages are off.
pub fn create_shop_standards() -> Standards {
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

### The run with the changes of the team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/team.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#the-run-with-the-changes-of-the-team-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```text
Functions.FewPaths, 1 warning
  A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.
src/price.gleam:19:1: [Functions.FewPaths] format_price has 3 paths and does more than route, the most is 2: move the case at line 20 into a function of its own

Lint.NoNestedCase, 1 warning
  Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.
src/price.gleam:22:7: [Lint.NoNestedCase] case nested inside case, factor it into a helper

Changed: Lint.NoNestedCase (severity: error -> warn), Functions.FewPaths (severity: error -> warn), Lint.NoErrorDiscard (exclude: none -> test/**)
Off: Naming.NoModulePrefix, Imports.DependencyLevels, Imports.ForbiddenDevelopmentDependencies
Baseline: 2 problems in 1 file
2 problems. STANDARDS.md was updated. AGENTS.md was updated. .github/pull_request_template.md is up to date. standards_baseline was not written, because the run found a problem that it does not have. Each of them is a warning, which does not fail the run. To accept them, run baseline record with each rule: Functions.FewPaths, Lint.NoNestedCase.
```

The nested case and the paths are warnings now, so the command exits with code 0. The `Changed:` and `Off:` lines show how your rules differ from the standards.

## Installation

```sh
gleam add --dev dream_quality dream_standards
```

Dream Standards 0.1.0 and Dream Quality 0.1.0 are not on Hex yet. Until they are, put these lines in `gleam.toml` in place of the command. Each one names one exact commit.

### The packages from GitHub <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/git_dependencies.toml"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#the-packages-from-github-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```toml
[dev-dependencies]
dream_quality = { git = "https://github.com/TrustBound/dream_quality.git", ref = "2397eb36745488a6c2a90e8cbccf86d44639c1e8" }
dream_standards = { git = "https://github.com/TrustBound/dream_standards.git", ref = "127eef14bb9737cafbf90a13d898d7568aa0cc8e" }
```

### Write the standards with init <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/commands/start.sh"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#write-the-standards-with-init-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```sh
gleam run -m dream_quality -- init --package=dream_standards
gleam run -m our_standards -- baseline record Imports.NoGitDependency
gleam run -m our_standards
```

The first command writes `dev/our_standards.gleam` with every rule of the package, and `STANDARDS.md` and `AGENTS.md`. The second command accepts the Git lines of `gleam.toml` into the baseline until both packages are on Hex. The third command runs the rules.

## Guides

- [Check a package](docs/guides/checking-a-package.md): add the rules to a package, run them, read a report, and change a rule.
- [A project of its own](docs/guides/own-project.md): check Dream Errors, Dream Test, Dream Snippets, Dream Quality and Dream Quality Matchers from a small project next to their code, as rule 12.6 asks.
- [The Dream Ecosystem Standards](DREAM_ECOSYSTEM_STANDARDS.md): the full text, with the checklist in section 14.
- [STANDARDS.md](STANDARDS.md): the page that Dream Quality writes from the rules of the package.

## Requirements

- Gleam 1.19.2 or newer.
- Erlang/OTP 28 or newer, as Dream Quality needs.
- Dream Quality, as a development dependency next to this package.

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely and is fully tested. All of them share one naming style. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

Dream Standards works on its own. You don't need the rest of Dream to use it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
