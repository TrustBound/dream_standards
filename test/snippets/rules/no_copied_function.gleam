import dream_quality.{set_severity}
import dream_quality/severity.{Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, no_copied_function}

/// The Dream standards, with `Lint.NoCopiedFunction` as a warning.
pub fn get_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_copied_function() |> set_severity(Warn))
}
