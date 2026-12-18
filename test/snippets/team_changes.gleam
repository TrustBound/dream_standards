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
