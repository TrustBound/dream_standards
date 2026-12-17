//// The Dream Ecosystem Standards, as rules that Dream Quality runs. Each
//// rule checks one rule of the standards, or the part of it that a tool can
//// prove, with the why and the link of Dream. A team adds all of them with
//// `add_package`, and can change or turn off each one with `set_rule`.
////
//// A person checks the other rules of the standards. Section 14 of the text
//// is the checklist.

import dream_quality.{
  type Rule, type RulePackage, create_package, set_link, set_why,
}
import dream_quality/rules/code
import dream_quality/rules/imports
import dream_quality/rules/names

/// The text of the standards at the version of this package. Each link adds
/// the heading of its rule.
const text_url =
  "https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md"

/// The levels of rule 12.6, from the lowest: the first table of the rule.
const levels = [
  ["dream_errors"],
  [
    "dream_quality", "dream_test", "dream_snippets", "dream_http_client",
    "dream_socket_server", "dream_ets", "dream_json", "dream_uuid",
    "dream_config",
  ],
  [
    "dream_http_server", "dream_opensearch", "dream_postgres", "dream_standards",
    "dream_quality_matchers",
  ],
  ["dream", "dream_mock_server", "dream_model", "dream_migrate"],
]

/// The five packages of rule 12.6 that a project of their own checks, each
/// with the packages that it must not have for its own tests and checks:
/// the second table of the rule.
const own_projects = [
  #("dream_errors", [
    "dream_test",
    "dream_quality",
    "dream_standards",
    "dream_snippets",
  ]),
  #("dream_test", ["dream_quality", "dream_standards", "dream_snippets"]),
  #("dream_snippets", ["dream_quality", "dream_standards"]),
  #("dream_quality", ["dream_standards"]),
  #("dream_quality_matchers", ["dream_standards"]),
]

/// Creates the rule package with all rules of the Dream Ecosystem Standards
/// that Dream Quality can prove today. Each rule is an error.
///
/// Returns the package `dream_standards` with five rules:
/// `Lint.NoNestedCase`, `Lint.NoErrorDiscard`, `Naming.NoModulePrefix`,
/// `Imports.DependencyLevels` and `Imports.ForbiddenDevelopmentDependencies`.
///
/// ### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality/command.{run_command}
/// import dream_quality/standards.{add_package, create_standards}
/// import dream_standards.{create_dream_standards}
///
/// pub fn main() -> Nil {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> run_command
/// }
/// ```
pub fn create_dream_standards() -> RulePackage {
  create_package(name: "dream_standards", rules: [
    no_nested_case(),
    no_error_discard(),
    no_module_prefix(),
    dependency_levels(),
    forbidden_development_dependencies(),
  ])
}

/// Creates the rule of rule 3.1: a `case` inside a `case` goes into a named
/// function.
///
/// Returns `Lint.NoNestedCase` with `max_depth` 1, for every Gleam file.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command}
/// import dream_quality/severity.{Off, Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, forbidden_development_dependencies,
///   no_error_discard, no_module_prefix, no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case is a warning, the
/// /// tests can drop a reason, and the rules about names and Dream packages
/// /// are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
/// }
/// ```
pub fn no_nested_case() -> Rule {
  code.no_nested_case(max_depth: 1)
  |> set_why(
    "Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.",
  )
  |> set_link(text_url <> "#31-never-nest-case")
}

/// Creates the rule of rule 6.1: a `case` directly on a call names the
/// reason of each `Error`.
///
/// Returns `Lint.NoErrorDiscard`, for every Gleam file.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command}
/// import dream_quality/severity.{Off, Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, forbidden_development_dependencies,
///   no_error_discard, no_module_prefix, no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case is a warning, the
/// /// tests can drop a reason, and the rules about names and Dream packages
/// /// are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
/// }
/// ```
pub fn no_error_discard() -> Rule {
  code.no_error_discard()
  |> set_why(
    "The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.",
  )
  |> set_link(text_url <> "#61-never-drop-a-reason")
}

/// Creates the rule of rule 4.2: a public function in `src` does not start
/// with the name of its module.
///
/// Returns `Naming.NoModulePrefix`. A clear conversion such as
/// `vector_to_list` in `vector.gleam` gets no report.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command}
/// import dream_quality/severity.{Off, Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, forbidden_development_dependencies,
///   no_error_discard, no_module_prefix, no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case is a warning, the
/// /// tests can drop a reason, and the rules about names and Dream packages
/// /// are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
/// }
/// ```
pub fn no_module_prefix() -> Rule {
  names.no_module_prefix()
  |> set_why("The module already gives the context.")
  |> set_link(text_url <> "#42-do-not-repeat-the-module-name")
}

/// Creates the first rule of rule 12.6: a Dream package ships only with
/// Dream packages at a lower level. It reads `[dependencies]` in
/// `gleam.toml`.
///
/// Returns `Imports.DependencyLevels` with the four levels of the first
/// table of 12.6. A package that is not in the table gets no report, so an
/// app or a package outside Dream gets none.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command}
/// import dream_quality/severity.{Off, Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, forbidden_development_dependencies,
///   no_error_discard, no_module_prefix, no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case is a warning, the
/// /// tests can drop a reason, and the rules about names and Dream packages
/// /// are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
/// }
/// ```
pub fn dependency_levels() -> Rule {
  imports.dependency_levels(from_lowest: levels)
  |> set_why(
    "What a package ships with is at a lower level. If two packages need each other there, the levels are wrong.",
  )
  |> set_link(text_url <> "#126-dependencies-point-down")
}

/// Creates the second rule of rule 12.6: five Dream packages do not have
/// the tools that check them as development dependencies. It reads
/// `[dev-dependencies]` in `gleam.toml`.
///
/// Returns `Imports.ForbiddenDevelopmentDependencies` with the lists of the
/// second table of 12.6: Dream Errors, Dream Test, Dream Snippets, Dream
/// Quality and Dream Quality Matchers. Any other package gets no report.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command}
/// import dream_quality/severity.{Off, Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, forbidden_development_dependencies,
///   no_error_discard, no_module_prefix, no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case is a warning, the
/// /// tests can drop a reason, and the rules about names and Dream packages
/// /// are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
/// }
/// ```
pub fn forbidden_development_dependencies() -> Rule {
  imports.forbidden_development_dependencies(for_packages: own_projects)
  |> set_why(
    "Without the project of its own, Dream Errors, Dream Test and the tools wait for each other at each new major version of Dream Errors. Then nobody can release first.",
  )
  |> set_link(text_url <> "#126-dependencies-point-down")
}
