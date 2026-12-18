import dream_quality.{set_severity}
import dream_quality/severity.{Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, no_lost_assertion}

/// The Dream standards, with `Tests.NoLostAssertion` as a warning.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_lost_assertion() |> set_severity(Warn))
}
