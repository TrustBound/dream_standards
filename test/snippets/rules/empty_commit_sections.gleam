import dream_quality.{set_severity}
import dream_quality/severity.{Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, empty_commit_sections}

/// The Dream standards, where an empty section is a warning.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(empty_commit_sections() |> set_severity(Warn))
}
