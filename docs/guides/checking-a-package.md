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
dream_quality = { git = "https://github.com/TrustBound/dream_quality.git", ref = "9d6c43055b5b9371a3d78d5fb8b5b5779ff0edf6" }
dream_standards = { git = "https://github.com/TrustBound/dream_standards.git", ref = "8e8f42e3aa9cceefddae51d45902ab161fb68c98" }
```

## Write the standards with init <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/commands/start.sh"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```sh
gleam run -m dream_quality -- init --package=dream_standards
gleam run -m our_standards
```

1. The first command writes `dev/our_standards.gleam`, with every rule of the package.
2. The second command runs the rules on `src`, `test` and `dev`.

### The file that init writes <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_quality/command.{run_command}
import dream_quality/standards.{add_package, create_standards}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  create_standards()
  |> add_package(create_dream_standards())
  |> run_command
}
```

`add_package` adds the five rules of the package. Dream Quality also runs its four rules of the `nolint` comments in each run.

## Read a report

This section runs the rules on a small package with two files. Each file breaks one rule.

### A function with a nested case <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/demo/price.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type Currency {
  Euro
  Dollar
}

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
import gleam/int

pub fn parse_cents_test() -> Int {
  case int.parse("12") {
    Ok(cents) -> cents
    Error(_) -> 0
  }
}
```

### A report with problems <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/problems.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Lint.NoErrorDiscard, 1 error
  The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.
test/price_test.gleam:6:5: [Lint.NoErrorDiscard] This pattern drops the reason. Name it and use it. If there is no reason, write `Error(Nil)`.

Lint.NoNestedCase, 1 error
  Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.
src/price.gleam:9:7: [Lint.NoNestedCase] case nested inside case, factor it into a helper

2 problems.
```

1. Each rule has a group. The first line of a group names the rule and the count.
2. The next line is the why of the rule, from the text of the standards.
3. Then each problem has one line: the file, the line, the column, the rule and what to do.
4. The last line gives the count of all problems.

An error makes the run exit with code 1, so CI fails. To see the why and the link of a rule again, run `gleam run -m our_standards -- explain Lint.NoNestedCase`.

When the rules find nothing, the run prints one line and exits with code 0.

### A clean run <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/clean.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
No problems.
```

## Change a rule, or turn it off

Nothing in the package is locked. Give `set_rule` your form of a rule.

### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_quality.{set_exclude, set_severity}
import dream_quality/command.{run_command}
import dream_quality/severity.{Off, Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{
  create_dream_standards, dependency_levels, forbidden_development_dependencies,
  no_error_discard, no_module_prefix, no_nested_case,
}

pub fn main() -> Nil {
  run_command(get_standards())
}

/// The standards of a team outside Dream: a nested case is a warning, the
/// tests can drop a reason, and the rules about names and Dream packages
/// are off.
pub fn get_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_nested_case() |> set_severity(Warn))
  |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
  |> set_rule(no_module_prefix() |> set_severity(Off))
  |> set_rule(dependency_levels() |> set_severity(Off))
  |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
}
```

### The run with the changes of the team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/output/team.txt"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Lint.NoNestedCase, 1 warning
  Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.
src/price.gleam:9:7: [Lint.NoNestedCase] case nested inside case, factor it into a helper

Changed: Lint.NoNestedCase (severity: error -> warn), Lint.NoErrorDiscard (exclude: none -> test/**)
Off: Naming.NoModulePrefix, Imports.DependencyLevels, Imports.ForbiddenDevelopmentDependencies
1 problem.
```

1. `no_nested_case() |> set_severity(Warn)` makes the rule a warning. A warning does not fail CI.
2. `no_error_discard() |> set_exclude(["test/**"])` leaves out the tests.
3. `set_severity(Off)` turns a rule off.

Each run shows what you changed, on the `Changed:` line, and the rules that are off, on the `Off:` line. So a reader of the report knows that your rules differ from the text.

## Check the rest with the checklist

The five rules prove only a part of the standards. The text says what a review checks: [section 14, the review checklist](../../DREAM_ECOSYSTEM_STANDARDS.md#14-review-checklist). A person, or a coding agent, goes through it for each change.

The rules also prove only a part of some rules:

- **4.2:** the rule reports a public function that starts with the module name. A person checks that each property reader starts with `get_`.
- **6.1:** the rule reports `Error(_)` in a `case` directly on a call. A person checks a reason that the code drops in another way.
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
