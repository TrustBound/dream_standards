import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{assertion_is_matcher, create_dream_standards}

/// The Dream standards, with `Tests.AssertionIsMatcher` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(assertion_is_matcher() |> set_severity(Off))
}
