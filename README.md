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
| 🏷️ **No module name in a function name** | `Naming.NoModulePrefix` reports a public function in `src` that starts with the name of its module, for rule 4.2. |
| 🪜 **Dependencies point down** | `Imports.DependencyLevels` reports a Dream package that ships with a Dream package at its own level or above, for rule 12.6. |
| 🧰 **The tools in a project of their own** | `Imports.ForbiddenDevelopmentDependencies` reports the five packages of rule 12.6 that use the tools that must check them from outside. |
| 💡 **A why and a link** | Each rule says why it exists, in the words of the text, and links to its rule in the text. |

### What a person checks

[The text of the standards](DREAM_ECOSYSTEM_STANDARDS.md) has all 67 rules.

| Feature | What you get |
| --- | --- |
| 📖 **The full text** | Each rule with why it exists, a counterexample and a correct example, also as a page of the docs. |
| ✅ **A checklist** | Section 14 of the text lists what a review checks. A person checks each rule, or part of a rule, that the five rules above do not prove. |
| 🧪 **Rules that agree with the text** | The tests run each rule on each correct example of the text, and the rule finds nothing. They also run it on each counterexample that it claims, and the rule finds it. |

### Your team decides

[The guide](docs/guides/checking-a-package.md#change-a-rule-or-turn-it-off) changes two rules and turns three off.

| Feature | What you get |
| --- | --- |
| ⚙️ **Change a rule** | Make a rule a warning, or leave out some files, with `set_rule`. |
| 🔕 **Turn a rule off** | Set the severity of a rule to `Off`. Each run shows what you changed. |
| 🧭 **Packages outside Dream** | The two rules of 12.6 know only the Dream packages of the tables in the text. Any other package gets no report from them. |

## A Quick Example

### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#write-the-standards-with-init-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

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

`init` writes this file to `dev/our_standards.gleam`. Run it with `gleam run -m our_standards`.

### Change a rule, or turn it off <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#the-changes-of-a-team-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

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

## Installation

```sh
gleam add --dev dream_quality dream_standards
```

Dream Standards 0.1.0 is not on Hex yet. Until it is, add it from GitHub as a Git dependency.

### Write the standards with init <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/commands/start.sh"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md#write-the-standards-with-init-"><img align="right" alt="Guide: Check a package" title="Guide: Check a package" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```sh
gleam run -m dream_quality -- init --package=dream_standards
gleam run -m our_standards
```

The first command writes `dev/our_standards.gleam` with every rule of the package. The second command runs the rules.

## Guides

- [Check a package](docs/guides/checking-a-package.md): add the rules to a package, run them, read a report, and change a rule.
- [A project of its own](docs/guides/own-project.md): check Dream Errors, Dream Test, Dream Snippets, Dream Quality and Dream Quality Matchers from a small project next to their code, as rule 12.6 asks.
- [The Dream Ecosystem Standards](DREAM_ECOSYSTEM_STANDARDS.md): the full text, with the checklist in section 14.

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
