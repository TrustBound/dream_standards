# Dream Standards 0.1.0 Release Notes

**Release Date:** not released yet

Dream Standards 0.1.0 is the first release. It gives the rules of the Dream Ecosystem Standards that Dream Quality can prove, and the full text of the standards.

## Key Highlights

- **99 rules of the standards, ready to run:** for rules 2.2 to 14: 70 that Dream Quality proves, and 29 checks that a reader does, from section 14 and rules 2.3, 3.2, 4.1, 12.1 and 12.3. Each has a link to its rule and a why from the text. The guide "Check a package" lists each one.
- **The text of the standards:** all 67 rules, with the review checklist for the rules that a person checks.
- **Rules that agree with the text:** each rule finds nothing in the correct examples of the text, and finds each counterexample that it claims. The rules of `todo`, doc comments and test files do not run on the correct examples, because the examples leave those out on purpose.
- **Your team decides:** change each rule or turn it off with `set_rule`.

## What's New

### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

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

`gleam run -m dream_quality -- init --package=dream_standards` writes this file.

## Known Limits

- Dream Standards and Dream Quality are not on Hex yet. Until they are, `gleam.toml` names one exact commit of Dream Quality, and the README gives the Git lines for both.
- The 70 rules that Dream Quality proves cover a part of the standards. The 29 checks of a reader cover the rest of section 14, and the parts of 4.1 that a tool cannot prove.
- No rule proves yet that a function named as its value has the form of 4.1: one return type that is not a `Result`, an `Option` or a list, a name that ends with the last word of that type, and the same form for each function of the package that gives the type. A reader checks it with `Naming.CorrectVerb`.
- No rule proves that the noun of a function that gives more than one item is plural, because no test of English plurals is certain ("sheep", "code"). A reader checks it with `Naming.PluralNoun`.
- The section of `AGENTS.md` for the Dream rules is 22,977 bytes and 3,757 words, about 5,700 tokens (bytes divided by 4). An agent reads it with each task.
- The five rules that read types ask the compiler for the public API, about half a second for each run, and the package must compile.
- The package has one Git dependency, on Dream Quality, until Dream Quality is on Hex. Its baseline holds that one problem of `Imports.NoGitDependency`.

## Testing

- 103 tests, 0 failed, 100% line coverage of `src` (317 of 317 lines). Gleam 1.19.2, Erlang/OTP 29, macOS 27.2.1 on an Apple M1 Max with 64 GB
- The tests read the 73 Gleam blocks of the text: 41 correct examples and 32 counterexamples
- 26 rules run on all 41 correct examples and find nothing
- The rules of 12.6 run on each row of the two tables of the rule
- The rules of 3.1, 4.2 and 6.1 run on six examples of the docs of the `dream` package, and give what those docs say about each one
- Dream Standards runs its rules on its own code, and finds no problem
- CI starts a new package with `init --package=dream_standards`, runs its standards, and compares each output with the docs

## Upgrading

### Migration Guide

This is the first release, so there is nothing to change. Add the packages:

```sh
gleam add --dev dream_quality dream_standards
```

## Documentation

- [README](https://github.com/TrustBound/dream_standards/blob/0.1.0/README.md)
- [Check a package](https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/checking-a-package.md)
- [A project of its own](https://github.com/TrustBound/dream_standards/blob/0.1.0/docs/guides/own-project.md)
- [The Dream Ecosystem Standards](https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md)
- [HexDocs](https://hexdocs.pm/dream_standards)

## Community

- [GitHub Issues](https://github.com/TrustBound/dream_standards/issues)
- [GitHub Discussions](https://github.com/TrustBound/dream/discussions)
