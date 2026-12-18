//// The Dream Ecosystem Standards, as rules that Dream Quality runs. Each
//// rule checks one rule of the standards, or the part of it that a tool can
//// prove, with the why and the link of Dream. A team adds all of them with
//// `add_package`, and can change or turn off each one with `set_rule`.
////
//// A person checks the other rules of the standards. Section 14 of the text
//// is the checklist.

import dream_quality.{
  type Rule, type RulePackage, ByReader, create_package, create_rule,
  set_guidance, set_include, set_link, set_part_guidance, set_why,
}
import dream_quality/rules/code.{banned_calls}
import dream_quality/rules/docs
import dream_quality/rules/errors
import dream_quality/rules/git.{
  type Template, NeedsScope, create_template, create_title_form,
}
import dream_quality/rules/imports
import dream_quality/rules/modules.{
  Imports, PrivateFunctions, PublicFunctions, Types, forbidden_imports,
}
import dream_quality/rules/names.{banned_first_words, banned_words}
import dream_quality/rules/tests

/// The text of the standards at the version of this package. Each link adds
/// the heading of its rule.
const text_url =
  "https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md"

/// The calls that keep global state, for rule 2.2: the list of the design.
const global_state_calls = [
  "persistent_term:put", "erlang:put", "application:set_env",
]

/// The short forms that the table of rule 4.3 forbids.
const short_words = [
  "ctx", "req", "res", "cfg", "msg", "val", "db", "conn", "args", "err", "idx",
  "acc",
]

/// The types of the title of a commit, from rule 12.1.
const commit_types = [
  "feat", "fix", "docs", "refactor", "test", "perf", "build", "ci", "chore",
]

/// The headings of the text of a commit, from rule 12.1.
const commit_headings = [
  "## Why This Change Was Made", "## What Was Changed",
  "## Note to Future Engineer",
]

/// The verbs that say nothing, from rule 4.8.
const empty_verbs = ["do", "manage"]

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
/// Returns the package `dream_standards` with 38 rules, in the order of the
/// text: from `Lint.BannedCalls` for rule 2.2 to
/// `Imports.ForbiddenDevelopmentDependencies` for rule 12.6. The guide
/// "Check a package" lists each one.
///
/// ### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality/command.{run_command}
/// import dream_quality/standards.{
///   add_package, create_standards, set_agent_document, set_baseline, set_document,
/// }
/// import dream_standards.{create_dream_standards}
///
/// pub fn main() -> Nil {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
///   |> run_command
/// }
/// ```
pub fn create_dream_standards() -> RulePackage {
  create_package(name: "dream_standards", rules: [
    no_global_state(),
    look_for_existing(),
    no_paired_options(),
    no_nested_case(),
    no_anonymous_logic(),
    no_kept_capture(),
    few_paths(),
    no_hidden_unused_parameter(),
    no_panic(),
    no_let_assert(),
    no_assert(),
    no_todo(),
    no_echo(),
    no_module_prefix(),
    no_property_without_get(),
    no_short_words(),
    no_empty_verbs(),
    no_needless_qualification(),
    no_module_and_folder(),
    internal_folders(),
    order_in_file(),
    no_error_discard(),
    no_dropped_error(),
    no_inspected_error(),
    no_fixed_option(),
    no_fixed_text(),
    no_hidden_imports_in_tests(),
    no_lost_assertion(),
    no_compared_bool(),
    one_matcher_per_file(),
    test_file_for_module(),
    module_doc(),
    function_doc(),
    type_doc(),
    constructor_doc(),
    constant_doc(),
    function_example(),
    commit_title(),
    commit_sections(),
    commit_section_order(),
    empty_commit_sections(),
    text_before_sections(),
    blank_line_after_title(),
    reason_in_why(),
    title_names_subject(),
    humor_in_note(),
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
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, few_paths,
///   forbidden_development_dependencies, no_error_discard, no_module_prefix,
///   no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(few_paths() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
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
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, few_paths,
///   forbidden_development_dependencies, no_error_discard, no_module_prefix,
///   no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(few_paths() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
/// }
/// ```
pub fn no_error_discard() -> Rule {
  code.no_error_discard()
  |> set_why(
    "The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.",
  )
  |> set_link(text_url <> "#61-never-drop-a-reason")
}

/// Creates the second rule of rule 6.1: a function of `gleam/result` or
/// `gleam/option` does not drop the error of a direct call to a function of
/// the package, when the type of that error is known.
///
/// Returns `Lint.NoDroppedError`. It reads types, so it runs only on a
/// package that builds.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_dropped_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_dropped_error}
///
/// /// The Dream standards, where the tests can drop a reason.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_dropped_error() |> set_exclude(["test/**"]))
/// }
/// ```
pub fn no_dropped_error() -> Rule {
  errors.no_dropped_error()
  |> set_why(
    "The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.",
  )
  |> set_link(text_url <> "#61-never-drop-a-reason")
}

/// Creates the rule of rule 6.4: `string.inspect` does not turn the error of
/// a direct call to a function of the package into text, when the type of
/// that error is known.
///
/// Returns `Lint.NoInspectedError`. It reads types, so it runs only on a
/// package that builds.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_inspected_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_inspected_error}
///
/// /// The Dream standards, where the command line is a system boundary.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_inspected_error() |> set_exclude(["src/cli/**"]))
/// }
/// ```
pub fn no_inspected_error() -> Rule {
  errors.no_inspected_error()
  |> set_why(
    "Code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled.",
  )
  |> set_link(text_url <> "#64-an-error-becomes-text-only-at-a-system-boundary")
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
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, few_paths,
///   forbidden_development_dependencies, no_error_discard, no_module_prefix,
///   no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(few_paths() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
/// }
/// ```
pub fn no_module_prefix() -> Rule {
  names.no_module_prefix()
  |> set_why("The module already gives the context.")
  |> set_link(text_url <> "#42-do-not-repeat-the-module-name")
}

/// Creates the first rule of rule 12.6: a Dream package depends only on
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
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, few_paths,
///   forbidden_development_dependencies, no_error_discard, no_module_prefix,
///   no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(few_paths() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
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
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document, set_rule,
/// }
/// import dream_standards.{
///   create_dream_standards, dependency_levels, few_paths,
///   forbidden_development_dependencies, no_error_discard, no_module_prefix,
///   no_nested_case,
/// }
///
/// pub fn main() -> Nil {
///   run_command(get_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nested_case() |> set_severity(Warn))
///   |> set_rule(few_paths() |> set_severity(Warn))
///   |> set_rule(no_error_discard() |> set_exclude(["test/**"]))
///   |> set_rule(no_module_prefix() |> set_severity(Off))
///   |> set_rule(dependency_levels() |> set_severity(Off))
///   |> set_rule(forbidden_development_dependencies() |> set_severity(Off))
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
/// }
/// ```
pub fn forbidden_development_dependencies() -> Rule {
  imports.forbidden_development_dependencies(for_packages: own_projects)
  |> set_why(
    "Without the project of its own, Dream Errors, Dream Test and the tools wait for each other at each new major version of Dream Errors. Then nobody can release first.",
  )
  |> set_link(text_url <> "#126-dependencies-point-down")
}

/// Creates the rule of rule 2.2: a module in `src` calls no function that keeps
/// global state.
///
/// Returns `Lint.BannedCalls` with the three calls of the design for 2.2:
/// `persistent_term:put`, `erlang:put` and `application:set_env`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_global_state.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_global_state}
///
/// /// The Dream standards, with `Lint.BannedCalls` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_global_state() |> set_severity(Warn))
/// }
/// ```
pub fn no_global_state() -> Rule {
  banned_calls(calls: global_state_calls)
  |> set_include(["src/**"])
  |> set_why(
    "If something happens, a reader can see it in the code. There is no global state, no hidden registration, no configuration that acts by itself.",
  )
  |> set_link(text_url <> "#22-explicit-is-better-than-implicit")
}

/// Creates the check of rule 2.3 that a reader does: a new function does a
/// job that no function of the package does yet.
///
/// Returns `Functions.LookForExisting`. No tool can prove it: two functions
/// with the same body can state two different facts, such as two defaults
/// that are both `10`, so it is an item of the checklist, with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/look_for_existing.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, look_for_existing}
///
/// /// The Dream standards, for a team that reviews new functions in another
/// /// way.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(look_for_existing() |> set_severity(Off))
/// }
/// ```
pub fn look_for_existing() -> Rule {
  create_rule(
    name: "Functions.LookForExisting",
    description: "A new function does a job that no function of the package does yet.",
    check: ByReader(
      steps: [
        "For each function that the change adds, say in one sentence what it does.",
        "Search the package for a function that already does that job, also under another name.",
        "Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.",
      ],
      good: "Each new function does a job that no other function does, and two bodies that are the same state two different facts.",
      fix: "Call the function that exists, and delete the new one.",
    ),
  )
  |> set_why(
    "Write the plainest code that does the job. Before you add a function or a concept, look for an existing one that does the job.",
  )
  |> set_link(text_url <> "#23-simple-is-better-than-clever")
}

/// Creates the rule of rule 2.4: no two `Option` fields of an opaque or
/// private type are both set or both empty at each place that builds it.
///
/// Returns `Types.NoPairedOptions`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_paired_options.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_paired_options}
///
/// /// The Dream standards, with `Types.NoPairedOptions` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_paired_options() |> set_severity(Warn))
/// }
/// ```
pub fn no_paired_options() -> Rule {
  code.no_paired_options()
  |> set_why(
    "Choose types that cannot hold a wrong value. That is better than a check that finds the wrong value later.",
  )
  |> set_link(text_url <> "#24-make-the-wrong-state-impossible")
}

/// Creates the rule of rule 3.2: an anonymous function in `src` is one call to
/// a named function.
///
/// Returns `Lint.NoAnonymousLogic`, for `src`. Test files can use `fn() { ...
/// }` for the body of an `it`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_anonymous_logic.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_anonymous_logic}
///
/// /// The Dream standards, with `Lint.NoAnonymousLogic` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_anonymous_logic() |> set_severity(Warn))
/// }
/// ```
pub fn no_anonymous_logic() -> Rule {
  code.no_anonymous_logic()
  |> set_include(["src/**"])
  |> set_why(
    "A closure hides what the code depends on. A named function is searchable, and it has a useful name in a stack trace.",
  )
  |> set_link(text_url <> "#32-no-closures-or-anonymous-functions-in-src")
}

/// Creates the rule of rule 3.2: a capture in `src` goes straight to a
/// function.
///
/// Returns `Lint.NoKeptCapture`, for `src`. It reports a capture that a
/// function returns or that a `let` keeps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_kept_capture.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_kept_capture}
///
/// /// The Dream standards, with `Lint.NoKeptCapture` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_kept_capture() |> set_severity(Warn))
/// }
/// ```
pub fn no_kept_capture() -> Rule {
  code.no_kept_capture()
  |> set_include(["src/**"])
  |> set_why(
    "Do not return a capture or keep it in a variable. Then it is a closure: the place that calls it does not show the value that it holds.",
  )
  |> set_link(text_url <> "#32-no-closures-or-anonymous-functions-in-src")
}

/// Creates the rule of rule 3.3: a function that does more than route has at
/// most two paths.
///
/// Returns `Functions.FewPaths` with `max_paths` 2, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/few_paths.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, few_paths}
///
/// /// The Dream standards, with `Functions.FewPaths` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(few_paths() |> set_severity(Warn))
/// }
/// ```
pub fn few_paths() -> Rule {
  code.few_paths(max_paths: 2)
  |> set_why(
    "A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.",
  )
  |> set_link(text_url <> "#33-one-job-for-each-function")
}

/// Creates the rule of rule 3.6: a private function that the module only calls
/// has no parameter that `_` hides.
///
/// Returns `Lint.NoHiddenUnusedParameter`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_hidden_unused_parameter.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_hidden_unused_parameter}
///
/// /// The Dream standards, with `Lint.NoHiddenUnusedParameter` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_hidden_unused_parameter() |> set_severity(Warn))
/// }
/// ```
pub fn no_hidden_unused_parameter() -> Rule {
  code.no_hidden_unused_parameter()
  |> set_why(
    "Do not hide an unused variable with `_`. Use `_name` only when an interface that you do not control needs the parameter.",
  )
  |> set_link(text_url <> "#36-no-warnings")
}

/// Creates the rule of rule 3.7: no `panic` in `src`.
///
/// Returns `Lint.NoPanic`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_panic.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_panic}
///
/// /// The Dream standards, with `Lint.NoPanic` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_panic() |> set_severity(Warn))
/// }
/// ```
pub fn no_panic() -> Rule {
  code.no_panic()
  |> set_include(["src/**"])
  |> set_why(
    "It stops the program of the user. Nobody can handle a crash in a library that they did not write.",
  )
  |> set_link(text_url <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src")
}

/// Creates the rule of rule 3.7: no `let assert` in `src`.
///
/// Returns `Lint.NoLetAssert`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_let_assert.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_let_assert}
///
/// /// The Dream standards, with `Lint.NoLetAssert` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_let_assert() |> set_severity(Warn))
/// }
/// ```
pub fn no_let_assert() -> Rule {
  code.no_let_assert()
  |> set_include(["src/**"])
  |> set_why(
    "It crashes when the value has another shape. Nobody can handle a crash in a library that they did not write.",
  )
  |> set_link(text_url <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src")
}

/// Creates the rule of rule 3.7: no `assert` in `src`.
///
/// Returns `Lint.NoAssert`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_assert.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_assert}
///
/// /// The Dream standards, with `Lint.NoAssert` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_assert() |> set_severity(Warn))
/// }
/// ```
pub fn no_assert() -> Rule {
  code.no_assert()
  |> set_include(["src/**"])
  |> set_why(
    "It crashes when the condition is false. Nobody can handle a crash in a library that they did not write.",
  )
  |> set_link(text_url <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src")
}

/// Creates the rule of rule 3.7: no `todo` in `src`.
///
/// Returns `Lint.NoTodo`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_todo.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_todo}
///
/// /// The Dream standards, with `Lint.NoTodo` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_todo() |> set_severity(Warn))
/// }
/// ```
pub fn no_todo() -> Rule {
  code.no_todo()
  |> set_include(["src/**"])
  |> set_why(
    "It crashes when somebody calls the function. Nobody can handle a crash in a library that they did not write.",
  )
  |> set_link(text_url <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src")
}

/// Creates the rule of rule 3.7: no `echo` in `src`.
///
/// Returns `Lint.NoEcho`, for `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_echo.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_echo}
///
/// /// The Dream standards, with `Lint.NoEcho` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_echo() |> set_severity(Warn))
/// }
/// ```
pub fn no_echo() -> Rule {
  code.no_echo()
  |> set_include(["src/**"])
  |> set_why(
    "It is for debugging. It prints the file and the line into the program of the user, and Gleam refuses to publish it",
  )
  |> set_link(text_url <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src")
}

/// Creates the rule of rule 4.2: a public function that reads a property starts
/// with `get_`.
///
/// Returns `Naming.NoPropertyWithoutGet`. It reports a public function named
/// `{type}_{field}` that only reads that field.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_property_without_get.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_property_without_get}
///
/// /// The Dream standards, with `Naming.NoPropertyWithoutGet` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_property_without_get() |> set_severity(Warn))
/// }
/// ```
pub fn no_property_without_get() -> Rule {
  names.no_property_without_get()
  |> set_why(
    "One rule covers every function. The name also says what it reads when it is imported unqualified.",
  )
  |> set_link(text_url <> "#42-do-not-repeat-the-module-name")
}

/// Creates the rule of rule 4.3: no name has a short form that the table of 4.3
/// forbids.
///
/// Returns `Naming.BannedWords` with the twelve short forms of the table of
/// 4.3: `ctx`, `req`, `res`, `cfg`, `msg`, `val`, `db`, `conn`, `args`, `err`,
/// `idx` and `acc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_short_words.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_short_words}
///
/// /// The Dream standards, with `Naming.BannedWords` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_short_words() |> set_severity(Warn))
/// }
/// ```
pub fn no_short_words() -> Rule {
  banned_words(words: short_words)
  |> set_why("Do not shorten a name.")
  |> set_link(text_url <> "#43-full-words")
}

/// Creates the rule of rule 4.8: no function starts with a verb that says
/// nothing.
///
/// Returns `Naming.BannedFirstWords` with `do` and `manage`, two of the
/// three verbs of 4.8. `process` is also a noun, as in `process_to_text`
/// or a function that gives the tests about processes, so a person checks
/// it from the checklist.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_empty_verbs.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_empty_verbs}
///
/// /// The Dream standards, with `Naming.BannedFirstWords` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_empty_verbs() |> set_severity(Warn))
/// }
/// ```
pub fn no_empty_verbs() -> Rule {
  banned_first_words(words: empty_verbs)
  |> set_why(
    "Words such as `process_`, `do_` and `manage_` say nothing, so they are not allowed.",
  )
  |> set_link(text_url <> "#48-when-no-prefix-fits")
}

/// Creates the rule of rule 5.1: a name keeps its module only when another name
/// clashes.
///
/// Returns `Imports.NoNeedlessQualification`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_needless_qualification.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_needless_qualification}
///
/// /// The Dream standards, with `Imports.NoNeedlessQualification` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_needless_qualification() |> set_severity(Warn))
/// }
/// ```
pub fn no_needless_qualification() -> Rule {
  modules.no_needless_qualification()
  |> set_why(
    "Dream code reads as a pipe of plain words. A prefix on each step is noise.",
  )
  |> set_link(text_url <> "#51-import-names-unqualified")
}

/// Creates the rule of rule 5.3: no name is both a public module and a folder
/// of public modules.
///
/// Returns `Modules.NoModuleAndFolder`. The main module of the package gets no
/// report.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_module_and_folder.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_module_and_folder}
///
/// /// The Dream standards, with `Modules.NoModuleAndFolder` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_module_and_folder() |> set_severity(Warn))
/// }
/// ```
pub fn no_module_and_folder() -> Rule {
  modules.no_module_and_folder()
  |> set_why("A name is never both a public module and a public folder.")
  |> set_link(text_url <> "#53-split-by-responsibility-never-by-length")
}

/// Creates the rule of rule 5.4: each hidden module is in the folder of its job
/// under `internal/`.
///
/// Returns `Modules.InternalFolders`. It reports a module directly in
/// `<package>/internal/`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/internal_folders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, internal_folders}
///
/// /// The Dream standards, with `Modules.InternalFolders` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(internal_folders() |> set_severity(Warn))
/// }
/// ```
pub fn internal_folders() -> Rule {
  modules.internal_folders()
  |> set_why("In `internal/`, each module is in the folder of its job.")
  |> set_link(text_url <> "#54-hidden-code-goes-under-internal")
}

/// Creates the rule of rule 5.5: the parts of a file come in the order of 5.5.
///
/// Returns `Modules.Order` with the order imports, types, public functions,
/// private functions. 5.5 does not place constants, so the rule does not check
/// them. The text gives no why for 5.5, so the rule has none.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/order_in_file.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, order_in_file}
///
/// /// The Dream standards, with `Modules.Order` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(order_in_file() |> set_severity(Warn))
/// }
/// ```
pub fn order_in_file() -> Rule {
  modules.order_in_file(order: [
    Imports,
    Types,
    PublicFunctions,
    PrivateFunctions,
  ])
  |> set_link(text_url <> "#55-order-in-a-file")
}

/// Creates the rule of rule 8.3: a private function does not take an `Option`
/// that each call gives the same way.
///
/// Returns `Functions.NoFixedOption`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_fixed_option.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_fixed_option}
///
/// /// The Dream standards, with `Functions.NoFixedOption` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_fixed_option() |> set_severity(Warn))
/// }
/// ```
pub fn no_fixed_option() -> Rule {
  code.no_fixed_option()
  |> set_why(
    "A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step.",
  )
  |> set_link(text_url <> "#83-build-with-a-pipe-end-with-one-call")
}

/// Creates the rule of rule 8.8: a private function does not choose by a fixed
/// text that each call gives.
///
/// Returns `Functions.NoFixedText`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_fixed_text.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_fixed_text}
///
/// /// The Dream standards, with `Functions.NoFixedText` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_fixed_text() |> set_severity(Warn))
/// }
/// ```
pub fn no_fixed_text() -> Rule {
  code.no_fixed_text()
  |> set_why(
    "A wrong name does not compile. A handler for a different message does not compile either.",
  )
  |> set_link(text_url <> "#88-pass-values-not-names-in-text")
}

/// Creates the rule of rule 9.1: no test imports a module under `internal/`.
///
/// Returns `Imports.Forbidden` with the patterns `*/internal` and
/// `*/internal/**`, for `test`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_hidden_imports_in_tests.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_hidden_imports_in_tests}
///
/// /// The Dream standards, with `Imports.Forbidden` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_hidden_imports_in_tests() |> set_severity(Warn))
/// }
/// ```
pub fn no_hidden_imports_in_tests() -> Rule {
  forbidden_imports(modules: ["*/internal", "*/internal/**"])
  |> set_include(["test/**"])
  |> set_why(
    "Tests call the public API, the way that a user does. They do not test private functions, and they do not call modules under `internal/`.",
  )
  |> set_link(text_url <> "#91-test-as-a-user")
}

/// Creates the rule of rule 9.2: no test throws the result of an assertion
/// away.
///
/// Returns `Tests.NoLostAssertion` with the end of an assertion of Dream Test,
/// `dream_test/matchers.or_fail_with`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_lost_assertion.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_lost_assertion}
///
/// /// The Dream standards, with `Tests.NoLostAssertion` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_lost_assertion() |> set_severity(Warn))
/// }
/// ```
pub fn no_lost_assertion() -> Rule {
  tests.no_lost_assertion(assertions: ["dream_test/matchers.or_fail_with"])
  |> set_why("It makes one assertion and compares exact values.")
  |> set_link(text_url <> "#92-each-test-is-written-out")
}

/// Creates the rule of rule 9.4: no matcher of `Bool` gets a comparison that
/// the test wrote.
///
/// Returns `Tests.NoComparedBool` with the matchers `be_true` and `be_false` of
/// Dream Test, and its step `should`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/no_compared_bool.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_compared_bool}
///
/// /// The Dream standards, with `Tests.NoComparedBool` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_compared_bool() |> set_severity(Warn))
/// }
/// ```
pub fn no_compared_bool() -> Rule {
  tests.no_compared_bool(
    matchers: ["dream_test/matchers.be_true", "dream_test/matchers.be_false"],
    steps: ["dream_test/matchers.should"],
  )
  |> set_why("Do not compute a `Bool` or a count and then compare it.")
  |> set_link(text_url <> "#94-every-assertion-is-a-matcher")
}

/// Creates the rule of rule 9.5: a file has one custom matcher.
///
/// Returns `Tests.OneMatcherPerFile` with the result type of a matcher of Dream
/// Test, `dream_test/types.MatchResult`, for the files of `test`. Rule 9.5
/// puts a custom matcher in `test/matchers/`. The matchers in `src` of a test
/// package are its API, so the rule does not read them.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/one_matcher_per_file.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, one_matcher_per_file}
///
/// /// The Dream standards, with `Tests.OneMatcherPerFile` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(one_matcher_per_file() |> set_severity(Warn))
/// }
/// ```
pub fn one_matcher_per_file() -> Rule {
  tests.one_matcher_per_file(type_name: "dream_test/types.MatchResult")
  |> set_include(["test/**"])
  |> set_why(
    "Put it in `test/matchers/`, one for each file, made so that other tests can use it.",
  )
  |> set_link(text_url <> "#95-a-custom-matcher-has-its-own-file")
}

/// Creates the rule of rule 9.6: each public module with a public function has
/// a test file.
///
/// Returns `Tests.TestFileForModule`. A hidden module, or a module with only
/// types or constants, needs no test file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/test_file_for_module.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, test_file_for_module}
///
/// /// The Dream standards, with `Tests.TestFileForModule` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(test_file_for_module() |> set_severity(Warn))
/// }
/// ```
pub fn test_file_for_module() -> Rule {
  tests.test_file_for_module()
  |> set_why("Tests call the public API, the way that a user does.")
  |> set_link(text_url <> "#96-where-test-code-goes")
}

/// Creates the rule of rule 10.1: each module in `src` starts with a `////`
/// doc.
///
/// Returns `Docs.ModuleDoc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/module_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, module_doc}
///
/// /// The Dream standards, with `Docs.ModuleDoc` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(module_doc() |> set_severity(Warn))
/// }
/// ```
pub fn module_doc() -> Rule {
  docs.module_doc()
  |> set_why("Each module starts with a `////` doc.")
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 10.1: each public function in `src` has a doc
/// comment.
///
/// Returns `Docs.FunctionDoc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/function_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, function_doc}
///
/// /// The Dream standards, with `Docs.FunctionDoc` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(function_doc() |> set_severity(Warn))
/// }
/// ```
pub fn function_doc() -> Rule {
  docs.function_doc()
  |> set_why(
    "A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.",
  )
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 10.1: each public type in `src` has a doc comment.
///
/// Returns `Docs.TypeDoc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/type_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, type_doc}
///
/// /// The Dream standards, with `Docs.TypeDoc` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(type_doc() |> set_severity(Warn))
/// }
/// ```
pub fn type_doc() -> Rule {
  docs.type_doc()
  |> set_why(
    "A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.",
  )
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 10.1: each constructor of a public type in `src`
/// has a doc comment.
///
/// Returns `Docs.ConstructorDoc`. The constructors of an opaque type do not
/// count.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/constructor_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{constructor_doc, create_dream_standards}
///
/// /// The Dream standards, with `Docs.ConstructorDoc` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(constructor_doc() |> set_severity(Warn))
/// }
/// ```
pub fn constructor_doc() -> Rule {
  docs.constructor_doc()
  |> set_why(
    "A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.",
  )
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 10.1: each public constant in `src` has a doc
/// comment.
///
/// Returns `Docs.ConstantDoc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/constant_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{constant_doc, create_dream_standards}
///
/// /// The Dream standards, with `Docs.ConstantDoc` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(constant_doc() |> set_severity(Warn))
/// }
/// ```
pub fn constant_doc() -> Rule {
  docs.constant_doc()
  |> set_why(
    "A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.",
  )
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 10.1: the doc comment of each public function in
/// `src` has an example.
///
/// Returns `Docs.FunctionExample`. It reports a doc comment with no Gleam
/// block.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/function_example.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, function_example}
///
/// /// The Dream standards, with `Docs.FunctionExample` as a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(function_example() |> set_severity(Warn))
/// }
/// ```
pub fn function_example() -> Rule {
  docs.function_example()
  |> set_why("Then give an example with its imports.")
  |> set_link(text_url <> "#101-document-every-public-item")
}

/// Creates the rule of rule 12.1 for the title of a commit: one of the nine
/// types, then the scope in brackets, then a colon and the words.
///
/// Returns `Git.CommitTitle` with the types `feat`, `fix`, `docs`,
/// `refactor`, `test`, `perf`, `build`, `ci` and `chore`, and a scope that
/// each title needs. The guidance says that the title names the main
/// subject of the commit, and what a scope is.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/commit_title.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{commit_title, create_dream_standards}
///
/// /// The Dream standards, where a title in another form is a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(commit_title() |> set_severity(Warn))
/// }
/// ```
pub fn commit_title() -> Rule {
  git.commit_title(create_title_form(types: commit_types, scope: NeedsScope))
  |> set_why(
    "In a long list of titles, a reader can tell this commit from each other one and can find it again.",
  )
  |> set_guidance(
    "The title names the main subject of the commit. The scope is the issue number, such as DRM-123, or the part of the project when there is no issue. Add ! before the colon for a breaking change.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the rule of rule 12.1 for the text of a commit: it has the three
/// headings of the standards.
///
/// Returns `Git.CommitSections` with the headings `## Why This Change Was
/// Made`, `## What Was Changed` and `## Note to Future Engineer`, with the
/// guidance of 12.1 for each heading.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/commit_sections.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_guidance}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{commit_sections, create_dream_standards}
///
/// /// The Dream standards, with the guidance of a team that writes its
/// /// messages in the terminal.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(
///     commit_sections()
///     |> set_guidance("Write the message with git commit, not with -m."),
///   )
/// }
/// ```
pub fn commit_sections() -> Rule {
  git.commit_sections(create_commit_template())
  |> set_why(
    "The diff already shows what changed. The message is the only place where the reason stays.",
  )
  |> set_guidance(
    "Run git config commit.cleanup scissors, so that Git keeps the ## headings.",
  )
  |> set_part_guidance(
    part: "## Why This Change Was Made",
    text: "The reason for the change. The diff already shows what changed.",
  )
  |> set_part_guidance(
    part: "## What Was Changed",
    text: "Each change, one per line.",
  )
  |> set_part_guidance(
    part: "## Note to Future Engineer",
    text: "The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the rule of rule 12.1 for the line after the title of a commit:
/// it is empty, so that Git and each tool can tell the title from the text.
///
/// Returns `Git.BlankLineAfterTitle`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/blank_line_after_title.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{blank_line_after_title, create_dream_standards}
///
/// /// The Dream standards, for a team whose tool writes the body itself.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(blank_line_after_title() |> set_severity(Off))
/// }
/// ```
pub fn blank_line_after_title() -> Rule {
  git.blank_line_after_title()
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the check of rule 12.1 that a reader does: the section `## Why This Change Was Made` gives the reason for the change.
///
/// Returns `Git.ReasonInWhy`. No tool can prove it, so it is an item of the
/// checklist, with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/reason_in_why.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, reason_in_why}
///
/// /// The Dream standards, for a team that reviews its messages in another way.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(reason_in_why() |> set_severity(Off))
/// }
/// ```
pub fn reason_in_why() -> Rule {
  create_rule(
    name: "Git.ReasonInWhy",
    description: "The section Why This Change Was Made gives the reason, not the diff again.",
    check: ByReader(
      steps: [
        "Read the section ## Why This Change Was Made of each commit.",
        "For each line, ask whether it says why the change was needed, or only says again what the diff shows.",
      ],
      good: "Each line gives a reason that the diff does not show.",
      fix: "Write the problem that the change solves, or the need that it meets.",
    ),
  )
  |> set_why(
    "The diff already shows what changed. The message is the only place where the reason stays.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the check of rule 12.1 that a reader does: the title names the main subject of the commit, and is true of it.
///
/// Returns `Git.TitleNamesSubject`. No tool can prove it, so it is an item of the
/// checklist, with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/title_names_subject.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, title_names_subject}
///
/// /// The Dream standards, for a team that reviews its titles in another way.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(title_names_subject() |> set_severity(Off))
/// }
/// ```
pub fn title_names_subject() -> Rule {
  create_rule(
    name: "Git.TitleNamesSubject",
    description: "The title of a commit names its main subject.",
    check: ByReader(
      steps: [
        "Read the title of each commit next to the titles of the commits before it.",
        "Ask whether the title alone tells this commit from each other one.",
        "Read the diff, and ask whether the title is true of it.",
      ],
      good: "The title names the main subject, and the diff does what it says.",
      fix: "Name the main subject of the change in the title.",
    ),
  )
  |> set_why(
    "In a long list of titles, a reader can tell this commit from each other one and can find it again.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the check of rule 12.1 that a reader does: a joke is only in `## Note to Future Engineer`, after the useful fact, and never about a person, a project or a tool.
///
/// Returns `Git.HumorInNote`. No tool can prove it, so it is an item of the
/// checklist, with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/humor_in_note.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, humor_in_note}
///
/// /// The Dream standards, for a team that reviews its messages in another way.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(humor_in_note() |> set_severity(Off))
/// }
/// ```
pub fn humor_in_note() -> Rule {
  create_rule(
    name: "Git.HumorInNote",
    description: "Humor is only in the note, and never about a person, a project or a tool.",
    check: ByReader(
      steps: [
        "Read each section of the message of each commit, and find each joke.",
        "Check that each joke is in ## Note to Future Engineer, after the useful fact.",
        "Check that no joke is about a person, a project or a tool.",
      ],
      good: "Each joke is in the note, after the fact, and laughs with the reader.",
      fix: "Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.",
    ),
  )
  |> set_why(
    "A person who reads that note probably just went through some pain with this code. So laugh with the reader, never at them.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the rule of rule 12.1 for the order of the sections of a commit:
/// the three headings come in the order of the text.
///
/// Returns `Git.CommitSectionOrder` with the same headings as
/// `commit_sections()`. A missing heading is the claim of that rule.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/commit_section_order.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{commit_section_order, create_dream_standards}
///
/// /// The Dream standards, where a heading out of order is a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(commit_section_order() |> set_severity(Warn))
/// }
/// ```
pub fn commit_section_order() -> Rule {
  git.commit_section_order(create_commit_template())
  |> set_why(
    "The diff already shows what changed. The message is the only place where the reason stays.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the rule of rule 12.1 for the text of each section of a commit:
/// each of the three sections has at least one line of text.
///
/// Returns `Git.EmptyCommitSection` with the same headings as
/// `commit_sections()`. Blank lines and the trailers of Git are no text.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/empty_commit_sections.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, empty_commit_sections}
///
/// /// The Dream standards, where an empty section is a warning.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(empty_commit_sections() |> set_severity(Warn))
/// }
/// ```
pub fn empty_commit_sections() -> Rule {
  git.empty_commit_sections(create_commit_template())
  |> set_why(
    "The diff already shows what changed. The message is the only place where the reason stays.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// Creates the rule of rule 12.1 for the start of the body of a commit: no
/// text comes before the first of the three sections.
///
/// Returns `Git.TextBeforeSections` with the same headings as
/// `commit_sections()`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/0.1.0/test/snippets/rules/text_before_sections.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, text_before_sections}
///
/// /// The Dream standards, where text before the first heading is allowed.
/// pub fn get_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(text_before_sections() |> set_severity(Off))
/// }
/// ```
pub fn text_before_sections() -> Rule {
  git.text_before_sections(create_commit_template())
  |> set_why(
    "The diff already shows what changed. The message is the only place where the reason stays.",
  )
  |> set_link(text_url <> "#121-a-commit-message-says-why")
}

/// The three headings of the text of a commit, for each rule of the
/// sections.
fn create_commit_template() -> Template {
  create_template(headings: commit_headings)
}
