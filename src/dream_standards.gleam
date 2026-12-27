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
import dream_quality/rules/api
import dream_quality/rules/code.{LastOnly, set_client_place}
import dream_quality/rules/docs
import dream_quality/rules/erlang
import dream_quality/rules/errors
import dream_quality/rules/git.{
  type ForbiddenPaths, type Template, NeedsScope, create_forbidden_paths,
  create_template, create_title_form, pull_request_labels, set_allowed_paths,
}
import dream_quality/rules/hidden_modules.{no_hidden_outside_internal}
import dream_quality/rules/imports.{no_git_dependencies, no_path_dependencies}
import dream_quality/rules/modules.{
  Imports, OpaqueTypeAccess, OwnPackageOnly, PrivateFunctions, PublicFunctions,
  Types, set_internal_callers,
}
import dream_quality/rules/names
import dream_quality/rules/tests.{set_optional_sections}

/// The text of the standards at the version of this package. Each link adds
/// the heading of its rule.
const text_url =
  "https://github.com/TrustBound/dream_standards/blob/1.0.1/DREAM_ECOSYSTEM_STANDARDS.md"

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

/// The verbs of the table of 4.1, as patterns of the whole name. A
/// conversion, `convert_{a}_to_{b}` or `{a}_to_{b}`, is `*_to_*`.
const table_verbs = [
  "create_*",
  "build_*",
  "get_*",
  "walk_*",
  "find_*",
  "count_*",
  "compare_*",
  "set_*",
  "add_*",
  "remove_*",
  "omit_*",
  "trim_*",
  "sort_*",
  "apply_*",
  "split_*",
  "join_*",
  "parse_*",
  "format_*",
  "serialize_*",
  "deserialize_*",
  "is_*",
  "has_*",
  "validate_*",
  "require_*",
  "match_*",
  "route_*",
  "handle_*",
  "recover_from_*",
  "authenticate_*",
  "authorize_*",
  "start_*",
  "run_*",
  "stop_*",
  "shutdown_*",
  "init_*",
  "load_*",
  "save_*",
  "print_*",
  "store_*",
  "restore_*",
  "delete_*",
  "copy_*",
  "*_to_*",
]

/// The types whose values hold their own name, so that a function that
/// gives one is named as that name: `no_nested_case` gives
/// `Lint.NoNestedCase`.
const self_named_types = ["Rule"]

/// The levels of rule 12.6, from the lowest: the first table of the rule.
/// The sections of a README, in the order of rule 10.2. The logo, the
/// tagline and the badges come before the first section, so they are not on
/// the list.
const readme_sections_list = [
  "What is *?", "Features", "A Quick Example", "Installation", "Guides",
  "Requirements", "About Dream", "Contributing", "License",
]

/// The sections of rule 12.5 that each release note has. Removed, Bug Fixes
/// and Known Limits can be left out, so they are not on the list.
const release_note_headings = [
  "Key Highlights", "What's New", "Testing", "Upgrading", "Documentation",
  "Community",
]

/// The files of rule 12.4. A path that ends with `/` is a folder that holds
/// a file, and a path with `*` must match a file.
const necessary_paths = [
  "README.md", "LICENSE", "CHANGELOG.md", "CONTRIBUTING.md",
  "CODE_OF_CONDUCT.md", "SECURITY.md", "docs/guides/", "releases/release-*.md",
  "Makefile", ".github/workflows/", ".gitignore",
]

/// The guides of a package.
const guide_paths = ["docs/guides/*.md"]

/// The module that reads files. A function that calls it reads storage, so
/// its name starts with `load_` and not with `get_` (4.1).
const storage_modules = ["simplifile"]

/// The Dream packages of the levels of rule 12.6. Each one maps its errors to
/// `dream_errors.Error` (6.3).
const dream_packages = [
  "dream_errors", "dream_quality", "dream_test", "dream_snippets",
  "dream_http_client", "dream_socket_server", "dream_ets", "dream_json",
  "dream_uuid", "dream_config", "dream_http_server", "dream_opensearch",
  "dream_postgres", "dream_standards", "dream_quality_matchers", "dream",
  "dream_mock_server", "dream_model", "dream_migrate", "dream_access",
  "dream_agent", "dream_agent_http", "dream_agent_voice",
]

const secret_patterns = [
  "**/.env",
  "**/.env.*",
  "**/*.pem",
  "**/*.key",
  "**/*.p12",
]

const allowed_secret_patterns = [
  "**/.env.example", "test/**/*.pem", "test/**/*.key", "test/**/*.p12",
]

const secret_why =
  "A file that holds a secret is never in Git. An example file with no real value in it, such as `.env.example`, is allowed."

const levels = [
  ["dream_errors"],
  [
    "dream_quality", "dream_test", "dream_snippets", "dream_http_client",
    "dream_socket_server", "dream_ets", "dream_json", "dream_uuid",
    "dream_config",
  ],
  [
    "dream_http_server", "dream_opensearch", "dream_postgres", "dream_standards",
    "dream_quality_matchers", "dream_access",
  ],
  ["dream", "dream_mock_server", "dream_model", "dream_migrate", "dream_agent"],
  ["dream_agent_http", "dream_agent_voice"],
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
/// Returns the package `dream_standards` with 100 rules, in the order of the
/// text: from `Lint.BannedCalls` for rule 2.2 to
/// `Imports.ForbiddenDevelopmentDependencies` for rule 12.6. The guide
/// "Check a package" lists each one.
///
/// ### The standards of a package <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/our_standards.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality/command.{run_command_line}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_agent_document,
///   set_baseline, set_document,
/// }
/// import dream_standards.{create_dream_standards}
///
/// pub fn main() -> Nil {
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of the package, for `main`.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_document("STANDARDS.md")
///   |> set_baseline("standards_baseline")
///   |> set_agent_document("AGENTS.md")
/// }
/// ```
pub fn create_dream_standards() -> RulePackage {
  create_package(name: "dream_standards", rules: [
    banned_calls(),
    look_for_existing(),
    no_paired_options(),
    no_nested_case(),
    no_anonymous_logic(),
    no_kept_capture(),
    closure_exception(),
    few_paths(),
    no_function_result(),
    no_hidden_unused_parameter(),
    no_panic(),
    no_let_assert(),
    no_assert(),
    no_todo(),
    no_echo(),
    no_get_from_storage(),
    bool_prefix(),
    listed_verb(),
    no_module_prefix(),
    no_property_without_get(),
    banned_words(),
    banned_first_words(),
    no_needless_qualification(),
    no_module_and_folder(),
    internal_folders(),
    hidden_outside_internal(),
    no_internal_attribute(),
    part_order(),
    no_error_discard(),
    no_dropped_error(),
    no_text_error(),
    no_nil_error(),
    shared_error(),
    no_inspected_error(),
    no_hidden_type(),
    client_place(),
    no_fixed_option(),
    no_fixed_text(),
    forbidden_imports(),
    no_hidden_code(),
    no_lost_assertion(),
    no_compared_bool(),
    one_matcher_per_file(),
    test_file_for_module(),
    arrange_act_assert(),
    module_doc(),
    function_doc(),
    type_doc(),
    constructor_doc(),
    constant_doc(),
    function_example(),
    readme_missing_section(),
    readme_extra_section(),
    readme_section_order(),
    fence_language(),
    guide_contents(),
    no_anonymous_fun(),
    commit_title(),
    commit_sections(),
    commit_section_order(),
    empty_commit_section(),
    text_before_sections(),
    blank_line_after_title(),
    reason_in_why(),
    title_names_subject(),
    humor_in_note(),
    branch_prefix(),
    pull_request_label(),
    necessary_files(),
    forbidden_files(),
    forbidden_files_ignored(),
    release_note_missing_section(),
    no_git_dependency(),
    no_path_dependency(),
    dependency_levels(),
    forbidden_development_dependencies(),
    no_dropped_reason(),
    text_at_boundary(),
    full_words(),
    correct_verb(),
    plural_noun(),
    value_name_only_makes(),
    prefix_proposal(),
    no_warnings(),
    formatted(),
    argument_order(),
    optional_facts_in_pipe(),
    each_fact_once(),
    mistake_does_not_compile(),
    public_has_use(),
    written_out(),
    name_states_behavior(),
    assertion_is_matcher(),
    attack_the_code(),
    fails_on_old_code(),
    full_coverage(),
    tested_block(),
    changelog_entry(),
    speak_well_of_others(),
    correct_labels(),
  ])
}

/// Creates the rule of rule 3.1: a `case` inside a `case` goes into a named
/// function.
///
/// Returns `Lint.NoNestedCase` with `max_depth` 1, for every Gleam file.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command_line}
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
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn create_shop_standards() -> Standards {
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
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command_line}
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
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_dropped_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_dropped_error}
///
/// /// The Dream standards, where the tests can drop a reason.
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_inspected_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_inspected_error}
///
/// /// The Dream standards, where the command line is a system boundary.
/// pub fn create_shop_standards() -> Standards {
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

/// Creates the rule of rule 4.1: a function whose name starts with `is_` or `has_` gives a `Bool`.
///
/// Returns `Functions.BoolPrefix` with the prefixes `is_` and `has_`, for each function in `src`, `test` and `dev`. The function writes its return type, and the type is `Bool`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/bool_prefix.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{bool_prefix, create_dream_standards}
///
/// /// The Dream standards, with `Functions.BoolPrefix` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(bool_prefix() |> set_severity(Off))
/// }
/// ```
pub fn bool_prefix() -> Rule {
  code.bool_prefix(["is_", "has_"])
  |> set_why("The verb says what happens.")
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the rule of rule 4.1: each function, public or private, starts
/// with a verb of the table of 4.1, or is named as the value that it gives.
///
/// Returns `Naming.ListedVerb` with the verbs of the table, `*_to_*` for a
/// conversion, and `Rule` as the type whose values hold their own name.
/// The rule reads all modules under `src`. What it cannot prove, it leaves
/// to the reader of `Naming.CorrectVerb`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/listed_verb.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, listed_verb}
///
/// /// The Dream standards, with `Naming.ListedVerb` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(listed_verb() |> set_severity(Warn))
/// }
/// ```
pub fn listed_verb() -> Rule {
  names.listed_verb(verbs: table_verbs, named_types: self_named_types)
  |> set_why("The verb says what happens. The noun says what it happens to.")
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the rule of rule 4.2: a public function in `src` does not start
/// with the name of its module.
///
/// Returns `Naming.NoModulePrefix`. A clear conversion such as
/// `vector_to_list` in `vector.gleam` gets no report.
///
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command_line}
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
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn create_shop_standards() -> Standards {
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
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command_line}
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
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn create_shop_standards() -> Standards {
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
/// ### The changes of a team <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/team_changes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude, set_severity}
/// import dream_quality/command.{run_command_line}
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
///   run_command_line(create_shop_standards())
/// }
///
/// /// The standards of a team outside Dream: a nested case and a function with
/// /// many paths are warnings, the tests can drop a reason, and the rules about
/// /// names and Dream packages are off.
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/banned_calls.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{banned_calls, create_dream_standards}
///
/// /// The Dream standards, with `Lint.BannedCalls` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(banned_calls() |> set_severity(Warn))
/// }
/// ```
pub fn banned_calls() -> Rule {
  code.banned_calls(calls: global_state_calls)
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/look_for_existing.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_paired_options.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_anonymous_logic.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_kept_capture.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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

/// Creates the check of rule 3.2 that a reader does: a closure in `src` is
/// one of the three exceptions of the rule.
///
/// Returns `Functions.ClosureException`. `Lint.NoAnonymousLogic` does not
/// report an anonymous function whose one call uses a name from outside
/// it, because the code does not show which exception it is. So it is an
/// item of the checklist, with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/closure_exception.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{closure_exception, create_dream_standards}
///
/// /// The Dream standards, for a team that reviews its closures in another
/// /// way.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(closure_exception() |> set_severity(Off))
/// }
/// ```
pub fn closure_exception() -> Rule {
  create_rule(
    name: "Functions.ClosureException",
    description: "A closure in src is one of the three exceptions of 3.2.",
    check: ByReader(
      steps: [
        "Find each anonymous function in src that the change adds and whose body uses a name from outside it, such as fn() { send_count(result, limit) }.",
        "Name the exception of 3.2 that it is: the start of a process, a callback that a framework stores, or a library outside Dream that takes only one shape of function, with a comment that says why.",
      ],
      good: "Each closure in src is one of the three exceptions, and its body is one call to a named function.",
      fix: "Give the value to a named function as a parameter, and pass that function.",
    ),
  )
  |> set_why(
    "A closure hides what the code depends on. In each case, the body is exactly one call to a named function.",
  )
  |> set_link(text_url <> "#32-no-closures-or-anonymous-functions-in-src")
}

/// Creates the rule of rule 3.3: a function that does more than route has at
/// most two paths.
///
/// Returns `Functions.FewPaths` with `max_paths` 2, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/few_paths.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_hidden_unused_parameter.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_panic.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_let_assert.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_assert.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_todo.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_echo.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_property_without_get.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/banned_words.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{banned_words, create_dream_standards}
///
/// /// The Dream standards, with `Naming.BannedWords` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(banned_words() |> set_severity(Warn))
/// }
/// ```
pub fn banned_words() -> Rule {
  names.banned_words(words: short_words)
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/banned_first_words.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{banned_first_words, create_dream_standards}
///
/// /// The Dream standards, with `Naming.BannedFirstWords` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(banned_first_words() |> set_severity(Warn))
/// }
/// ```
pub fn banned_first_words() -> Rule {
  names.banned_first_words(words: empty_verbs)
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_needless_qualification.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_module_and_folder.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// Returns `Modules.InternalFolders`. It reports a module directly in a
/// folder of hidden modules: `<package>/internal/`, or the folder that each
/// pattern of `internal_modules` in the `gleam.toml` of its package names.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/internal_folders.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// Returns `Modules.PartOrder` with the order imports, types, public functions,
/// private functions. 5.5 does not place constants, so the rule does not check
/// them. The text gives no why for 5.5, so the rule has none.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/part_order.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, part_order}
///
/// /// The Dream standards, with `Modules.PartOrder` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(part_order() |> set_severity(Warn))
/// }
/// ```
pub fn part_order() -> Rule {
  modules.part_order(order: [
    Imports,
    Types,
    PublicFunctions,
    PrivateFunctions,
  ])
  |> set_link(text_url <> "#55-order-in-a-file")
}

/// Creates the rule of rule 8.2: a connection, a client or a server is the last plain argument.
///
/// Returns `Functions.ClientPlace` with the types `Connection`, `Client` and `Server`, and the place `LastOnly`. `argument_order()` asks a reader for the rest of 8.2: the subject first, and `by:` for a person who acts.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/client_place.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{client_place, create_dream_standards}
///
/// /// The Dream standards, with `Functions.ClientPlace` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(client_place() |> set_severity(Off))
/// }
/// ```
pub fn client_place() -> Rule {
  code.client_place(types: ["Connection", "Client", "Server"])
  |> set_client_place(LastOnly)
  |> set_why(
    "A connection, a client or a server is the last plain argument. Labels come after it.",
  )
  |> set_link(text_url <> "#82-then-what-does-the-work-then-labels")
}

/// Creates the rule of rule 8.3: a private function does not take an `Option`
/// that each call gives the same way.
///
/// Returns `Functions.NoFixedOption`, for every Gleam file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_fixed_option.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_fixed_text.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// Returns `Imports.ForbiddenImports` with the patterns `*/internal` and
/// `*/internal/**`, for `test`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/forbidden_imports.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, forbidden_imports}
///
/// /// The Dream standards, with `Imports.ForbiddenImports` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(forbidden_imports() |> set_severity(Warn))
/// }
/// ```
pub fn forbidden_imports() -> Rule {
  modules.forbidden_imports(modules: ["*/internal", "*/internal/**"])
  |> set_include(["test/**"])
  |> set_why(
    "Tests call the public API, the way that a user does. They do not test private functions, and they do not call modules under `internal/`.",
  )
  |> set_link(text_url <> "#91-test-as-a-user")
}

/// Creates the rule of rule 9.1 for the rest of the hidden code: a test
/// uses no item with `@internal`, and calls no hidden module or Erlang
/// file of `internal/` with `@external`.
///
/// Returns `Tests.NoHiddenCode`, with its include `test/**`. The hidden
/// modules come from `internal_modules` in `gleam.toml`, or `internal/`
/// when the line is not there.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_hidden_code.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_exclude}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_hidden_code}
///
/// /// The Dream standards, for a team whose fixtures call hidden code.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_hidden_code() |> set_exclude(["test/fixtures/**"]))
/// }
/// ```
pub fn no_hidden_code() -> Rule {
  tests.no_hidden_code()
  |> set_why(
    "A test does not use an `@internal` item, and does not call a hidden module or an Erlang file under `internal/` with `@external`.",
  )
  |> set_link(text_url <> "#91-test-as-a-user")
}

/// Creates the rule of rule 9.2: no test throws the result of an assertion
/// away.
///
/// Checks the final assertion step in Dream Test 3 (`or_fail_with`) and
/// Dream Test 4 (`require_match`).
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_lost_assertion.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_lost_assertion() |> set_severity(Warn))
/// }
/// ```
pub fn no_lost_assertion() -> Rule {
  tests.no_lost_assertion(assertions: [
    "dream_test/matchers.or_fail_with",
    "dream_test/matchers.require_match",
  ])
  |> set_why(
    "`// Assert` makes one assertion on that name and compares exact values.",
  )
  |> set_link(text_url <> "#92-each-test-is-written-out")
}

/// Creates the rule of rule 9.4: no matcher of `Bool` gets a comparison that
/// the test wrote.
///
/// Checks comparisons passed through `should` to Dream Test 3's `be_true`
/// and `be_false` or Dream Test 4's `match_true` and `match_false`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_compared_bool.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_compared_bool() |> set_severity(Warn))
/// }
/// ```
pub fn no_compared_bool() -> Rule {
  tests.no_compared_bool(
    matchers: [
      "dream_test/matchers.be_true",
      "dream_test/matchers.be_false",
      "dream_test/matchers.match_true",
      "dream_test/matchers.match_false",
    ],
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/one_matcher_per_file.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/test_file_for_module.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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

/// Creates the rule of rule 9.2: each test has the comment lines
/// `// Arrange`, `// Act` and `// Assert`, in order, each with a statement
/// under it.
///
/// Returns `Tests.ArrangeActAssert` for the `it` and `skip` of
/// `dream_test/unit` and `dream_test/unit_context`. `// Arrange` is
/// optional, for a test with nothing to set up. No line joins two
/// sections, so Act and Assert are never in one pipe. `written_out()` asks
/// a reader for the rest of 9.2: one assertion on the value that Act named.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/arrange_act_assert.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{arrange_act_assert, create_dream_standards}
///
/// /// The Dream standards, with `Tests.ArrangeActAssert` as a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(arrange_act_assert() |> set_severity(Warn))
/// }
/// ```
pub fn arrange_act_assert() -> Rule {
  tests.arrange_act_assert(
    functions: [
      "dream_test/unit.it",
      "dream_test/unit.skip",
      "dream_test/unit_context.it",
      "dream_test/unit_context.skip",
    ],
    sections: ["Arrange", "Act", "Assert"],
  )
  |> set_optional_sections(["Arrange"])
  |> set_why(
    "Act and Assert are never in one pipe. A reader sees where the value came from and what is tested, without the two mixed together.",
  )
  |> set_link(text_url <> "#92-each-test-is-written-out")
}

/// Creates the rule of rule 10.1: each module in `src` starts with a `////`
/// doc.
///
/// Returns `Docs.ModuleDoc`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/module_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/function_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/type_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/constructor_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/constant_doc.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/function_example.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/commit_title.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/commit_sections.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/blank_line_after_title.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/reason_in_why.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/title_names_subject.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/humor_in_note.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/commit_section_order.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/empty_commit_section.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Warn}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, empty_commit_section}
///
/// /// The Dream standards, where an empty section is a warning.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(empty_commit_section() |> set_severity(Warn))
/// }
/// ```
pub fn empty_commit_section() -> Rule {
  git.empty_commit_section(create_commit_template())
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
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/text_before_sections.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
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
/// pub fn create_shop_standards() -> Standards {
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

/// Creates the rule of rule 3.5: a public function returns a value, not a function.
///
/// Returns `Api.NoFunctionResult`. It reads the types of the public API.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_function_result.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_function_result}
///
/// /// The Dream standards, with `Api.NoFunctionResult` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_function_result() |> set_severity(Off))
/// }
/// ```
pub fn no_function_result() -> Rule {
  api.no_function_result()
  |> set_why(
    "A function takes plain arguments and returns a value. It does not return a function for the caller to chain.",
  )
  |> set_link(text_url <> "#35-return-values-not-functions")
}

/// Creates the rule of rule 4.1: a function that starts with `get_` reads no file.
///
/// Returns `Naming.NoGetFromStorage` with `storage` set to `simplifile`. A function that reads a file starts with `load_`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_get_from_storage.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_get_from_storage}
///
/// /// The Dream standards, with `Naming.NoGetFromStorage` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_get_from_storage() |> set_severity(Off))
/// }
/// ```
pub fn no_get_from_storage() -> Rule {
  names.no_get_from_storage(storage: storage_modules)
  |> set_why("The verb says what happens. The noun says what it happens to.")
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the rule of rule 5.4: only the modules under `<package>/internal/` are hidden.
///
/// Returns `Modules.HiddenOutsideInternal`. It reads the line `internal_modules` of `gleam.toml`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/hidden_outside_internal.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, hidden_outside_internal}
///
/// /// The Dream standards, with `Modules.HiddenOutsideInternal` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(hidden_outside_internal() |> set_severity(Off))
/// }
/// ```
pub fn hidden_outside_internal() -> Rule {
  no_hidden_outside_internal()
  |> set_why(
    "Gleam has only `pub`. By default, Gleam treats `src/<package>/internal/` as hidden, so `gleam.toml` needs no `internal_modules` line.",
  )
  |> set_link(text_url <> "#54-hidden-code-goes-under-internal")
}

/// Creates the rule of rule 5.4 and 7.5 for `@internal`: it is only for a
/// function or a constant that must stay in the module of an opaque type.
///
/// Returns `Api.NoInternalAttribute` with `OpaqueTypeAccess` and
/// `OwnPackageOnly`, because no Dream package calls the `@internal` code of
/// another package. It reports `@internal` in a hidden module, an item
/// that can move to a hidden module, and a function or a constant that only
/// tests use.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_internal_attribute.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality/rules/modules.{AnyPackage, set_internal_callers}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_internal_attribute}
///
/// /// The Dream standards, for a package whose @internal code another
/// /// package calls.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_internal_attribute() |> set_internal_callers(AnyPackage))
/// }
/// ```
pub fn no_internal_attribute() -> Rule {
  modules.no_internal_attribute(allow: OpaqueTypeAccess)
  |> set_internal_callers(OwnPackageOnly)
  |> set_why(
    "`@internal` is only for a function or a constant that must stay in the module of an opaque type: only that module can build or read the type, and another module of the package needs it. No package calls the `@internal` code of another package.",
  )
  |> set_link(text_url <> "#54-hidden-code-goes-under-internal")
}

/// Creates the rule of rule 6.2: a public `Result` has an error type, not `String`.
///
/// Returns `Api.NoTextError`. It reads the types of the public API.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_text_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_text_error}
///
/// /// The Dream standards, with `Api.NoTextError` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_text_error() |> set_severity(Off))
/// }
/// ```
pub fn no_text_error() -> Rule {
  api.no_text_error()
  |> set_why(
    "A public function returns `Result(value, SomeError)`. The error type has one constructor for each thing that can go wrong.",
  )
  |> set_link(text_url <> "#62-typed-errors-only")
}

/// Creates the rule of rule 6.2: a public `Result` has an error type, not `Nil`.
///
/// Returns `Api.NoNilError`. It reads the types of the public API.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_nil_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_nil_error}
///
/// /// The Dream standards, with `Api.NoNilError` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_nil_error() |> set_severity(Off))
/// }
/// ```
pub fn no_nil_error() -> Rule {
  api.no_nil_error()
  |> set_why(
    "Do not use `String` or `Nil` as a public error. The error type has one constructor for each thing that can go wrong.",
  )
  |> set_link(text_url <> "#62-typed-errors-only")
}

/// Creates the rule of rule 6.3: each error type of a Dream package reaches `dream_errors.Error`.
///
/// Returns `Api.SharedError` with the shared type `dream_errors.Error` and the packages of the levels of 12.6.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/shared_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, shared_error}
///
/// /// The Dream standards, with `Api.SharedError` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(shared_error() |> set_severity(Off))
/// }
/// ```
pub fn shared_error() -> Rule {
  api.shared_error(
    module: "dream_errors",
    name: "Error",
    packages: dream_packages,
  )
  |> set_why(
    "Every Dream package that can fail maps its own error to `dream_errors.Error(cause)`. An app then matches on one type for every package.",
  )
  |> set_link(text_url <> "#63-packages-share-one-error-type")
}

/// Creates the rule of rule 7.4: a public signature names only types that a user can import.
///
/// Returns `Api.NoHiddenType`. It reads the types of the public API.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_hidden_type.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_hidden_type}
///
/// /// The Dream standards, with `Api.NoHiddenType` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_hidden_type() |> set_severity(Off))
/// }
/// ```
pub fn no_hidden_type() -> Rule {
  api.no_hidden_type()
  |> set_why(
    "If a public function shows a type from `internal/`, the docs print `@internal` and a name that users cannot import. Declare a public type in its public module.",
  )
  |> set_link(text_url <> "#74-a-public-signature-names-only-public-types")
}

/// Creates the rule of rule 10.2: the README has each section of the list.
///
/// Returns `Docs.ReadmeMissingSection` with the sections of 10.2. `What is *?` stands for the name of each package.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/readme_missing_section.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, readme_missing_section}
///
/// /// The Dream standards, with `Docs.ReadmeMissingSection` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(readme_missing_section() |> set_severity(Off))
/// }
/// ```
pub fn readme_missing_section() -> Rule {
  docs.readme_missing_section(readme_sections_list)
  |> set_why("These sections, in this order, with no others:")
  |> set_link(text_url <> "#102-every-readme-has-the-same-shape")
}

/// Creates the rule of rule 10.2: the README has no section that is not on the list.
///
/// Returns `Docs.ReadmeExtraSection` with the sections of 10.2.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/readme_extra_section.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, readme_extra_section}
///
/// /// The Dream standards, with `Docs.ReadmeExtraSection` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(readme_extra_section() |> set_severity(Off))
/// }
/// ```
pub fn readme_extra_section() -> Rule {
  docs.readme_extra_section(readme_sections_list)
  |> set_why("These sections, in this order, with no others:")
  |> set_link(text_url <> "#102-every-readme-has-the-same-shape")
}

/// Creates the rule of rule 10.2: the sections of the README are in the order of the list.
///
/// Returns `Docs.ReadmeSectionOrder` with the sections of 10.2.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/readme_section_order.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, readme_section_order}
///
/// /// The Dream standards, with `Docs.ReadmeSectionOrder` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(readme_section_order() |> set_severity(Off))
/// }
/// ```
pub fn readme_section_order() -> Rule {
  docs.readme_section_order(readme_sections_list)
  |> set_why("These sections, in this order, with no others:")
  |> set_link(text_url <> "#102-every-readme-has-the-same-shape")
}

/// Creates the rule of rule 10.3: each code fence names its language.
///
/// Returns `Docs.FenceLanguage`. It reads each Markdown file.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/fence_language.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, fence_language}
///
/// /// The Dream standards, with `Docs.FenceLanguage` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(fence_language() |> set_severity(Off))
/// }
/// ```
pub fn fence_language() -> Rule {
  docs.fence_language()
  |> set_why("Every fence names its language.")
  |> set_link(text_url <> "#103-every-code-block-is-tested")
}

/// Creates the rule of rule 10.4: each guide links to its own headings.
///
/// Returns `Docs.GuideContents` for the guides in `docs/guides/`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/guide_contents.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, guide_contents}
///
/// /// The Dream standards, with `Docs.GuideContents` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(guide_contents() |> set_severity(Off))
/// }
/// ```
pub fn guide_contents() -> Rule {
  docs.guide_contents(guide_paths)
  |> set_why(
    "A guide takes the reader through one real problem from start to finish. It has a table of contents at the top, working code early, numbered steps, common pitfalls, and where to go next.",
  )
  |> set_link(text_url <> "#104-guides-solve-a-problem")
}

/// Creates the rule of rule 11: Erlang code passes named functions, not anonymous ones.
///
/// Returns `Erlang.NoAnonymousFun`. It reads the Erlang files of `src`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_anonymous_fun.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_anonymous_fun}
///
/// /// The Dream standards, with `Erlang.NoAnonymousFun` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_anonymous_fun() |> set_severity(Off))
/// }
/// ```
pub fn no_anonymous_fun() -> Rule {
  erlang.no_anonymous_fun()
  |> set_why(
    "Use it only when Gleam has no way to do the job. Keep it thin, and put the logic and the types in Gleam.",
  )
  |> set_link(text_url <> "#11-processes-and-erlang-code")
}

/// Creates the rule of rule 12.3: a branch starts with `feature/`, `fix/` or `release/`.
///
/// Returns `Git.BranchPrefix` with the prefixes `feature/`, `fix/` and `release/`, and `main` as the base branch. 12.3 names `feature/` and `fix/`. Dream also works on a branch `release/<version>` for each release, so the rule allows it too.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/branch_prefix.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{branch_prefix, create_dream_standards}
///
/// /// The Dream standards, with `Git.BranchPrefix` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(branch_prefix() |> set_severity(Off))
/// }
/// ```
pub fn branch_prefix() -> Rule {
  git.branch_prefix(["feature/", "fix/", "release/"], base: ["main"])
  |> set_why(
    "`main` is the only long-lived branch. Work on `feature/…` or `fix/…`, and open a pull request.",
  )
  |> set_link(text_url <> "#123-branches-and-pull-requests")
}

/// Creates the rule of rule 12.3: a pull request has a label. `correct_labels()` asks a reader whether the label is the correct one.
///
/// Returns `Git.PullRequestLabel`. It reads the labels of the pull request that `--pull-request` gives.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/pull_request_label.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, pull_request_label}
///
/// /// The Dream standards, with `Git.PullRequestLabel` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(pull_request_label() |> set_severity(Off))
/// }
/// ```
pub fn pull_request_label() -> Rule {
  pull_request_labels()
  |> set_why("Give each pull request the correct labels.")
  |> set_link(text_url <> "#123-branches-and-pull-requests")
}

/// Creates the rule of rule 12.4: the package has each file of 12.4.
///
/// Returns `Files.NecessaryFiles` with the files of 12.4. A folder must hold a file, and `releases/release-*.md` must match one.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/necessary_files.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, necessary_files}
///
/// /// The Dream standards, with `Files.NecessaryFiles` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(necessary_files() |> set_severity(Off))
/// }
/// ```
pub fn necessary_files() -> Rule {
  modules.necessary_files(necessary_paths)
  |> set_why("The files that every package has")
  |> set_link(text_url <> "#124-the-files-that-every-package-has")
}

/// Creates the rule of rule 12.4: no file that holds a secret is in Git.
///
/// Returns `Git.ForbiddenFiles` with the files of environment settings, `.env` and `.env.*`, and the keys and certificates `*.pem`, `*.key` and `*.p12`, in any folder. `.env.example` is allowed, and so is a key or certificate under `test/`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/forbidden_files.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, forbidden_files}
///
/// /// The Dream standards, with `Git.ForbiddenFiles` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(forbidden_files() |> set_severity(Off))
/// }
/// ```
pub fn forbidden_files() -> Rule {
  git.forbidden_files(secret_paths())
  |> set_why(secret_why)
  |> set_link(text_url <> "#124-the-files-that-every-package-has")
}

/// Creates the rule of rule 12.4: `.gitignore` names the files that hold a secret, so that `git add .` never adds one.
///
/// Returns `Git.ForbiddenFilesIgnored` with the same files as `forbidden_files()`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/forbidden_files_ignored.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, forbidden_files_ignored}
///
/// /// The Dream standards, with `Git.ForbiddenFilesIgnored` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(forbidden_files_ignored() |> set_severity(Off))
/// }
/// ```
pub fn forbidden_files_ignored() -> Rule {
  git.forbidden_files_ignored(secret_paths())
  |> set_why(secret_why)
  |> set_link(text_url <> "#124-the-files-that-every-package-has")
}

/// Creates the rule of rule 12.5: each release note has the six sections that 12.5 asks of each note.
///
/// Returns `Docs.ReleaseNoteMissingSection` with Key Highlights, What's New, Testing, Upgrading, Documentation and Community. Removed, Bug Fixes and Known Limits can be left out.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/release_note_missing_section.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, release_note_missing_section}
///
/// /// The Dream standards, with `Docs.ReleaseNoteMissingSection` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(release_note_missing_section() |> set_severity(Off))
/// }
/// ```
pub fn release_note_missing_section() -> Rule {
  docs.release_note_missing_section(release_note_headings)
  |> set_why(
    "Release notes have these sections: Key Highlights, What's New, Removed, Bug Fixes, Known Limits, Testing, Upgrading, Documentation, Community. Leave out Removed, Bug Fixes or Known Limits when there is nothing to say.",
  )
  |> set_link(text_url <> "#125-releases")
}

/// Creates the rule of rule 12.5: `gleam.toml` has no dependency with a Git address.
///
/// Returns `Imports.NoGitDependency`. It reads `dependencies` and `dev-dependencies`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_git_dependency.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_git_dependency}
///
/// /// The Dream standards, with `Imports.NoGitDependency` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_git_dependency() |> set_severity(Off))
/// }
/// ```
pub fn no_git_dependency() -> Rule {
  no_git_dependencies()
  |> set_why(
    "A published package depends only on Hex packages. It has no path or Git dependency, also not for development.",
  )
  |> set_link(text_url <> "#125-releases")
}

/// Creates the rule of rule 12.5: `gleam.toml` has no dependency with a path.
///
/// Returns `Imports.NoPathDependency`. It reads `dependencies` and `dev-dependencies`.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_path_dependency.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_path_dependency}
///
/// /// The Dream standards, with `Imports.NoPathDependency` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_path_dependency() |> set_severity(Off))
/// }
/// ```
pub fn no_path_dependency() -> Rule {
  no_path_dependencies()
  |> set_why(
    "A published package depends only on Hex packages. It has no path or Git dependency, also not for development.",
  )
  |> set_link(text_url <> "#125-releases")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 6.1: no Error(_) in src drops a reason.
///
/// Returns `Errors.NoDroppedReason`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_dropped_reason.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_dropped_reason}
///
/// /// The Dream standards, with `Errors.NoDroppedReason` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_dropped_reason() |> set_severity(Off))
/// }
/// ```
pub fn no_dropped_reason() -> Rule {
  create_rule(
    name: "Errors.NoDroppedReason",
    description: "No Error(_) in src drops a reason.",
    check: ByReader(
      steps: [
        "Search the changed files of src for Error(_) and for a case clause that does not name the error.",
        "For each one, ask whether it throws a reason away, also where Lint.NoErrorDiscard does not look: a case on a value, not on a call.",
      ],
      good: "Each error keeps its reason, or the code says in its type why there is none.",
      fix: "Keep the reason in the error, or map it to a constructor that holds it.",
    ),
  )
  |> set_why(
    "The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.",
  )
  |> set_link(text_url <> "#61-never-drop-a-reason")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 6.4: errors stay typed, and become text only at a boundary.
///
/// Returns `Errors.TextAtBoundary`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/text_at_boundary.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, text_at_boundary}
///
/// /// The Dream standards, with `Errors.TextAtBoundary` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(text_at_boundary() |> set_severity(Off))
/// }
/// ```
pub fn text_at_boundary() -> Rule {
  create_rule(
    name: "Errors.TextAtBoundary",
    description: "Errors stay typed, and become text only at a boundary.",
    check: ByReader(
      steps: [
        "Find each place in the change where an error becomes text.",
        "For each one, ask whether it is a system boundary: a log, a response to a client, or a message to a person.",
        "For each public error type, check that it has one constructor for each thing that can go wrong.",
      ],
      good: "Each error is a type until a boundary, and only the boundary makes text of it.",
      fix: "Return the typed error, and make the text at the boundary.",
    ),
  )
  |> set_why(
    "Code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled.",
  )
  |> set_link(text_url <> "#64-an-error-becomes-text-only-at-a-system-boundary")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 4.3: names are full words.
///
/// Returns `Naming.FullWords`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/full_words.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, full_words}
///
/// /// The Dream standards, with `Naming.FullWords` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(full_words() |> set_severity(Off))
/// }
/// ```
pub fn full_words() -> Rule {
  create_rule(
    name: "Naming.FullWords",
    description: "Names are full words.",
    check: ByReader(
      steps: [
        "Read each name that the change adds: functions, types, constructors, fields, parameters and variables.",
        "For each short form, check that it is one that everyone knows, such as id, http, url or json.",
      ],
      good: "Each name is made of full words.",
      fix: "Write the word out.",
    ),
  )
  |> set_why(
    "Do not shorten a name. The allowed short forms are the ones that everyone knows, such as `id`, `http`, `url`, `html`, `json`, `xml`, `sql` and `api`.",
  )
  |> set_link(text_url <> "#43-full-words")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 4.1: each function starts with the correct verb.
///
/// Returns `Naming.CorrectVerb`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/correct_verb.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{correct_verb, create_dream_standards}
///
/// /// The Dream standards, with `Naming.CorrectVerb` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(correct_verb() |> set_severity(Off))
/// }
/// ```
pub fn correct_verb() -> Rule {
  create_rule(
    name: "Naming.CorrectVerb",
    description: "Each function starts with the correct verb.",
    check: ByReader(
      steps: [
        "For each function that the change adds, say in one sentence what it does.",
        "Find its first word in the table of 4.1, and compare the job of that verb with your sentence.",
        "For each function whose name starts with no verb of the table, check the four conditions of \"A function named as the value that it gives\" in 4.1.",
        "For each function that gives a type on the list `named_types` of `Naming.ListedVerb`, read the name that the value holds, write it in snake case, and compare it with the name of the function: `no_nested_case` makes the rule `NoNestedCase`. If they differ, rename the function to the snake case of the value's name, or give it a verb.",
        "For each function with no verb that has one word, no parameter, or a return type that is an alias or comes from another package, check the four conditions and the two exceptions of 4.1: a builder step, and a factory where only one thing can be meant. If none holds, give the function the verb of its job.",
      ],
      good: "The job of each first word is what the function does, and each function with no verb meets the four conditions.",
      fix: "Rename the function to the verb whose job it does, everywhere in one change.",
    ),
  )
  |> set_why("The verb says what happens. The noun says what it happens to.")
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 4.1, "The noun shows how many": the noun of a function is plural when it
/// gives more than one item.
///
/// Returns `Naming.PluralNoun`, an item of the checklist with its steps.
/// No verb of the table says how many items the function gives, and no
/// test of English plurals is certain ("sheep", "code"), so a person checks
/// it.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/plural_noun.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, plural_noun}
///
/// /// The Dream standards, with `Naming.PluralNoun` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(plural_noun() |> set_severity(Off))
/// }
/// ```
pub fn plural_noun() -> Rule {
  create_rule(
    name: "Naming.PluralNoun",
    description: "The noun of a function is plural when it gives more than one item.",
    check: ByReader(
      steps: [
        "For each function that the change adds, read its return type, and say if it gives more than one item.",
        "For each one that gives more than one item, read the last word of its name, and say if that word has a plural.",
      ],
      good: "Each function that gives more than one item ends with a plural noun, where the word has a plural: `find_imports` and `load_orders` give a list, `find_import` and `load_order` give one.",
      fix: "Rename the function to the plural noun, everywhere in one change.",
    ),
  )
  |> set_why(
    "A verb says nothing about how many items come back. The plural is for the reader of the call.",
  )
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 4.1: a function named as the value that it gives only makes the value.
///
/// Returns `Naming.ValueNameOnlyMakes`, an item of the checklist with its
/// steps. This is condition 3 of the four. A tool cannot prove that a body
/// reads no storage and changes nothing, so a person checks it.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/value_name_only_makes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, value_name_only_makes}
///
/// /// The Dream standards, with `Naming.ValueNameOnlyMakes` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(value_name_only_makes() |> set_severity(Off))
/// }
/// ```
pub fn value_name_only_makes() -> Rule {
  create_rule(
    name: "Naming.ValueNameOnlyMakes",
    description: "A function named as the value that it gives only makes the value.",
    check: ByReader(
      steps: [
        "List each function that the change adds whose name starts with no verb of the table of 4.1.",
        "Read the body of each one, and list each thing that it does besides make the value: a read of storage, a process that it starts, a change to a state.",
      ],
      good: "Each function named as its value only makes the value. Its parameters set the value up. It reads nothing from storage, starts nothing and changes nothing.",
      fix: "Give the function the verb of the table of 4.1 whose job it does, everywhere in one change.",
    ),
  )
  |> set_why(
    "Such a function is a named value. A function that does work, can fail, or gives a different kind of thing keeps its verb.",
  )
  |> set_link(text_url <> "#41-functions-are-verb_noun")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 4.8: each new prefix has a pull request to Dream.
///
/// Returns `Naming.PrefixProposal`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/prefix_proposal.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, prefix_proposal}
///
/// /// The Dream standards, with `Naming.PrefixProposal` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(prefix_proposal() |> set_severity(Off))
/// }
/// ```
pub fn prefix_proposal() -> Rule {
  create_rule(
    name: "Naming.PrefixProposal",
    description: "Each new prefix has a pull request to Dream.",
    check: ByReader(
      steps: [
        "List each first word of a function that the table of 4.1 does not have.",
        "For each one, find the pull request to Dream that adds it to the naming page.",
      ],
      good: "Each new prefix has a pull request to Dream.",
      fix: "Open a pull request to Dream that adds the prefix, with its purpose, when to use it, examples and when not to use it.",
    ),
  )
  |> set_why(
    "A forced prefix tells the reader something false. A private verb in each package gives the same job many names.",
  )
  |> set_link(text_url <> "#48-when-no-prefix-fits")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 3.6: zero warnings.
///
/// Returns `Code.NoWarnings`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/no_warnings.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, no_warnings}
///
/// /// The Dream standards, with `Code.NoWarnings` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(no_warnings() |> set_severity(Off))
/// }
/// ```
pub fn no_warnings() -> Rule {
  create_rule(
    name: "Code.NoWarnings",
    description: "Zero warnings.",
    check: ByReader(
      steps: [
        "Run gleam build --warnings-as-errors.",
      ],
      good: "The build has no warning.",
      fix: "Write the missing code, or remove what is not used. Do not hide a value with _.",
    ),
  )
  |> set_why(
    "Code compiles with zero warnings. Do not hide an unused variable with `_`.",
  )
  |> set_link(text_url <> "#36-no-warnings")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 3.8: the code is formatted.
///
/// Returns `Code.Formatted`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/formatted.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, formatted}
///
/// /// The Dream standards, with `Code.Formatted` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(formatted() |> set_severity(Off))
/// }
/// ```
pub fn formatted() -> Rule {
  create_rule(
    name: "Code.Formatted",
    description: "The code is formatted.",
    check: ByReader(
      steps: [
        "Run gleam format --check src test.",
      ],
      good: "The check finds nothing to change.",
      fix: "Run gleam format.",
    ),
  )
  |> set_why("Run `gleam format`. Do not argue with it.")
  |> set_link(text_url <> "#38-format")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 8.2: the subject is first, then what does the work, then labels.
///
/// Returns `Api.ArgumentOrder`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/argument_order.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{argument_order, create_dream_standards}
///
/// /// The Dream standards, with `Api.ArgumentOrder` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(argument_order() |> set_severity(Off))
/// }
/// ```
pub fn argument_order() -> Rule {
  create_rule(
    name: "Api.ArgumentOrder",
    description: "The subject is first, then what does the work, then labels.",
    check: ByReader(
      steps: [
        "For each public function that the change adds, find its subject, the value that it acts on.",
        "Check that the subject is first, and the labels last. `Functions.ClientPlace` checks the place of a connection, a client or a server.",
        "Check that a person who acts is by:.",
      ],
      good: "Each new function has the same order as the other functions of the package.",
      fix: "Put the parameters in the order of 8.1 and 8.2.",
    ),
  )
  |> set_why(
    "A connection, a client or a server is the last plain argument. Labels come after it.",
  )
  |> set_link(text_url <> "#82-then-what-does-the-work-then-labels")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 8.3: optional facts are pipe steps.
///
/// Returns `Api.OptionalFactsInPipe`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/optional_facts_in_pipe.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, optional_facts_in_pipe}
///
/// /// The Dream standards, with `Api.OptionalFactsInPipe` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(optional_facts_in_pipe() |> set_severity(Off))
/// }
/// ```
pub fn optional_facts_in_pipe() -> Rule {
  create_rule(
    name: "Api.OptionalFactsInPipe",
    description: "Optional facts are pipe steps.",
    check: ByReader(
      steps: [
        "For each public function that the change adds, list its parameters.",
        "For each one, ask whether a caller always needs it.",
      ],
      good: "Each optional fact, or fact that can repeat, is a pipe step, and only needed facts are arguments.",
      fix: "Make the optional fact a pipe step that sets it.",
    ),
  )
  |> set_why(
    "A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step.",
  )
  |> set_link(text_url <> "#83-build-with-a-pipe-end-with-one-call")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 8.4: no two arguments of one call can disagree.
///
/// Returns `Api.EachFactOnce`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/each_fact_once.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, each_fact_once}
///
/// /// The Dream standards, with `Api.EachFactOnce` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(each_fact_once() |> set_severity(Off))
/// }
/// ```
pub fn each_fact_once() -> Rule {
  create_rule(
    name: "Api.EachFactOnce",
    description: "No two arguments of one call can disagree.",
    check: ByReader(
      steps: [
        "For each public function that the change adds, take two of its arguments at a time.",
        "Ask whether one of them already holds the other, such as a person who already has an organization.",
      ],
      good: "No call can name a fact two times.",
      fix: "Take the argument away, and read the fact from the value that holds it.",
    ),
  )
  |> set_why(
    "Say each fact once. The person already has an organization, so this call can name a wrong one.",
  )
  |> set_link(text_url <> "#84-say-each-fact-once")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 8.7: the compiler stops each mistake that it can.
///
/// Returns `Api.MistakeDoesNotCompile`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/mistake_does_not_compile.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, mistake_does_not_compile}
///
/// /// The Dream standards, with `Api.MistakeDoesNotCompile` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(mistake_does_not_compile() |> set_severity(Off))
/// }
/// ```
pub fn mistake_does_not_compile() -> Rule {
  create_rule(
    name: "Api.MistakeDoesNotCompile",
    description: "The compiler stops each mistake that it can.",
    check: ByReader(
      steps: [
        "List what a user can get wrong with each public function that the change adds.",
        "For each mistake, ask whether the compiler stops it.",
      ],
      good: "The compiler stops each mistake that a type can stop.",
      fix: "Make the required fact an argument, or give the unfinished value its own type.",
    ),
  )
  |> set_why(
    "A required fact is an argument. If a pipe step sets a required fact, the unfinished value has its own type.",
  )
  |> set_link(text_url <> "#87-a-mistake-does-not-compile")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 7.5: each public name has a user who needs it, and none is public for a test.
///
/// Returns `Api.PublicHasUse`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/public_has_use.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, public_has_use}
///
/// /// The Dream standards, with `Api.PublicHasUse` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(public_has_use() |> set_severity(Off))
/// }
/// ```
pub fn public_has_use() -> Rule {
  create_rule(
    name: "Api.PublicHasUse",
    description: "Each public name has a user who needs it, and none is public for a test.",
    check: ByReader(
      steps: [
        "For each name that the change makes public, name the user who needs it.",
        "Check that no test is its only caller.",
      ],
      good: "Each public name has a user outside the tests.",
      fix: "Make the name private, and test it through the public API.",
    ),
  )
  |> set_why(
    "You cannot take back a public name without breaking users. A public function for a test is also a shortcut around black-box testing.",
  )
  |> set_link(
    text_url <> "#75-nothing-is-public-without-a-use-and-a-test-is-not-a-use",
  )
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.2: each case is its own it, with Arrange, Act and Assert.
///
/// Returns `Tests.WrittenOut`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/written_out.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, written_out}
///
/// /// The Dream standards, with `Tests.WrittenOut` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(written_out() |> set_severity(Off))
/// }
/// ```
pub fn written_out() -> Rule {
  create_rule(
    name: "Tests.WrittenOut",
    description: "Each case is its own it, with one assertion on the value that Act named.",
    check: ByReader(
      steps: [
        "Read each test that the change adds.",
        "Check that Act runs the code one time, that Assert makes one assertion on the value that Act named, and that it compares exact values. Tests.ArrangeActAssert checks the comment lines of the parts.",
      ],
      good: "Each it tests one case, with one assertion on the named value.",
      fix: "Split the test into one it for each case, and name the value that Act gives.",
    ),
  )
  |> set_why(
    "`// Assert` makes one assertion on that name and compares exact values.",
  )
  |> set_link(text_url <> "#92-each-test-is-written-out")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.3: each test name states the behavior, and stays true if the code or the test is rewritten.
///
/// Returns `Tests.NameStatesBehavior`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/name_states_behavior.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, name_states_behavior}
///
/// /// The Dream standards, with `Tests.NameStatesBehavior` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(name_states_behavior() |> set_severity(Off))
/// }
/// ```
pub fn name_states_behavior() -> Rule {
  create_rule(
    name: "Tests.NameStatesBehavior",
    description: "Each test name states the behavior, and stays true if the code or the test is rewritten.",
    check: ByReader(
      steps: [
        "Read the name of each test that the change adds.",
        "Ask whether the name stays true if the code is written another way, or the test checks the same behavior another way.",
      ],
      good: "Each name states what the code does for a user.",
      fix: "Rename the test to the behavior that it shows.",
    ),
  )
  |> set_why(
    "The name is then independent of the implementation. You can rewrite the code, or test the same behavior in a different way, and the name is still true.",
  )
  |> set_link(
    text_url <> "#93-a-test-name-states-the-behavior-not-how-it-is-tested",
  )
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.4: each assertion is a matcher.
///
/// Returns `Tests.AssertionIsMatcher`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/assertion_is_matcher.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{assertion_is_matcher, create_dream_standards}
///
/// /// The Dream standards, with `Tests.AssertionIsMatcher` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(assertion_is_matcher() |> set_severity(Off))
/// }
/// ```
pub fn assertion_is_matcher() -> Rule {
  create_rule(
    name: "Tests.AssertionIsMatcher",
    description: "Each assertion is a matcher.",
    check: ByReader(
      steps: [
        "Read the Assert part of each test that the change adds.",
        "Check that no test computes a Bool or a count and then compares it.",
      ],
      good: "Each assertion is a matcher of Dream Test or of test/matchers/.",
      fix: "Use the matcher that says what failed, or write one in test/matchers/.",
    ),
  )
  |> set_why("Do not compute a `Bool` or a count and then compare it.")
  |> set_link(text_url <> "#94-every-assertion-is-a-matcher")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.7: the tests attack the code.
///
/// Returns `Tests.AttackTheCode`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/attack_the_code.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{attack_the_code, create_dream_standards}
///
/// /// The Dream standards, with `Tests.AttackTheCode` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(attack_the_code() |> set_severity(Off))
/// }
/// ```
pub fn attack_the_code() -> Rule {
  create_rule(
    name: "Tests.AttackTheCode",
    description: "The tests attack the code.",
    check: ByReader(
      steps: [
        "For each function that the change adds or changes, list the inputs that can break it: nothing, the edges, the wrong thing, too much, the wrong order, a broken world and a hostile user.",
        "Find a test for each one that applies.",
      ],
      good: "Each kind of input that can break the code has a test.",
      fix: "Write the test for each missing kind.",
    ),
  )
  |> set_why(
    "A person who wants to show that code works picks input that works. The bugs are in the input that nobody tried.",
  )
  |> set_link(text_url <> "#97-try-to-make-the-code-fail")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.7: for a bug fix, the test fails on the old code.
///
/// Returns `Tests.FailsOnOldCode`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/fails_on_old_code.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, fails_on_old_code}
///
/// /// The Dream standards, with `Tests.FailsOnOldCode` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(fails_on_old_code() |> set_severity(Off))
/// }
/// ```
pub fn fails_on_old_code() -> Rule {
  create_rule(
    name: "Tests.FailsOnOldCode",
    description: "For a bug fix, the test fails on the old code.",
    check: ByReader(
      steps: [
        "Run the new test on the code before the fix.",
        "Check that it fails there, and passes with the fix.",
      ],
      good: "The test fails on the old code and passes on the new code.",
      fix: "Change the test until it fails on the old code.",
    ),
  )
  |> set_why("A bug that you find is a success. Keep its test.")
  |> set_link(text_url <> "#97-try-to-make-the-code-fail")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 9.1: coverage is 100%.
///
/// Returns `Tests.FullCoverage`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/full_coverage.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, full_coverage}
///
/// /// The Dream standards, with `Tests.FullCoverage` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(full_coverage() |> set_severity(Off))
/// }
/// ```
pub fn full_coverage() -> Rule {
  create_rule(
    name: "Tests.FullCoverage",
    description: "Coverage is 100%.",
    check: ByReader(
      steps: [
        "Run gleam test, and read the coverage line of each file of src.",
      ],
      good: "Each file of src has 100% coverage.",
      fix: "Test the missing lines through the public API, or delete code that no public call reaches.",
    ),
  )
  |> set_why(
    "Hidden code that no public call can reach is dead code. Delete it.",
  )
  |> set_link(text_url <> "#91-test-as-a-user")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 10.3: each code block has a tested file and a badge.
///
/// Returns `Docs.TestedBlock`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/tested_block.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, tested_block}
///
/// /// The Dream standards, with `Docs.TestedBlock` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(tested_block() |> set_severity(Off))
/// }
/// ```
pub fn tested_block() -> Rule {
  create_rule(
    name: "Docs.TestedBlock",
    description: "Each code block has a tested file and a badge.",
    check: ByReader(
      steps: [
        "For each code block that the change adds to a doc, find its file under test/snippets/.",
        "Check the heading with the badge above it, and run gleam run -m dream_snippets.",
      ],
      good: "Each block has its file, its badge, and Dream Snippets finds no problem.",
      fix: "Put the code in a file under test/snippets/, run it from a test, and add the heading with the badge.",
    ),
  )
  |> set_why(
    "A block with no tested source can be wrong, and nobody knows until a reader tries it.",
  )
  |> set_link(text_url <> "#103-every-code-block-is-tested")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 12.5: the changelog has an entry.
///
/// Returns `Docs.ChangelogEntry`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/changelog_entry.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{changelog_entry, create_dream_standards}
///
/// /// The Dream standards, with `Docs.ChangelogEntry` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(changelog_entry() |> set_severity(Off))
/// }
/// ```
pub fn changelog_entry() -> Rule {
  create_rule(
    name: "Docs.ChangelogEntry",
    description: "The changelog has an entry.",
    check: ByReader(
      steps: [
        "Read the entry of the next version in CHANGELOG.md.",
        "Check that it names each change that a user sees.",
      ],
      good: "The changelog names each change of this pull request that a user sees.",
      fix: "Add the entry under the next version.",
    ),
  )
  |> set_why(
    "The tag, `gleam.toml`, the changelog and the release notes name the same version.",
  )
  |> set_link(text_url <> "#125-releases")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 10.5: nothing speaks badly of another project.
///
/// Returns `Docs.SpeakWellOfOthers`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/speak_well_of_others.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{create_dream_standards, speak_well_of_others}
///
/// /// The Dream standards, with `Docs.SpeakWellOfOthers` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(speak_well_of_others() |> set_severity(Off))
/// }
/// ```
pub fn speak_well_of_others() -> Rule {
  create_rule(
    name: "Docs.SpeakWellOfOthers",
    description: "Nothing speaks badly of another project.",
    check: ByReader(
      steps: [
        "Read each text that the change adds: docs, comments, commit messages and the pull request.",
        "Find each place that names another project, tool or person, and read it again.",
      ],
      good: "Each such place states the fact and the reason.",
      fix: "State the fact and the reason, with no judgment and no joke about them.",
    ),
  )
  |> set_why(
    "Never speak badly of another project, tool or person. This includes jokes about them.",
  )
  |> set_link(text_url <> "#105-tone")
}

/// Creates the check of the review checklist that a reader does, for rule
/// 12.3: each pull request has the correct labels.
///
/// Returns `Git.CorrectLabels`, an item of the checklist with its steps.
///
/// ### Change the rule <a href="https://github.com/TrustBound/dream_standards/blob/1.0.1/test/snippets/rules/correct_labels.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_quality.{set_severity}
/// import dream_quality/severity.{Off}
/// import dream_quality/standards.{
///   type Standards, add_package, create_standards, set_rule,
/// }
/// import dream_standards.{correct_labels, create_dream_standards}
///
/// /// The Dream standards, with `Git.CorrectLabels` off.
/// pub fn create_shop_standards() -> Standards {
///   create_standards()
///   |> add_package(create_dream_standards())
///   |> set_rule(correct_labels() |> set_severity(Off))
/// }
/// ```
pub fn correct_labels() -> Rule {
  create_rule(
    name: "Git.CorrectLabels",
    description: "Each pull request has the correct labels.",
    check: ByReader(
      steps: [
        "Read the labels of the pull request.",
        "Compare them with what the change does.",
      ],
      good: "Each label is true of the change.",
      fix: "Set the labels that say what the change does.",
    ),
  )
  |> set_why("Give each pull request the correct labels.")
  |> set_link(text_url <> "#123-branches-and-pull-requests")
}

/// The three headings of the text of a commit, for each rule of the
/// sections.
fn create_commit_template() -> Template {
  create_template(headings: commit_headings)
}

fn secret_paths() -> ForbiddenPaths {
  create_forbidden_paths(patterns: secret_patterns)
  |> set_allowed_paths(patterns: allowed_secret_patterns)
}
