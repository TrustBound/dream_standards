import dream_quality.{set_severity}
import dream_quality/severity.{Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{arrange_act_assert, create_dream_standards}

/// The Dream standards, with `Tests.ArrangeActAssert` as a warning.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(arrange_act_assert() |> set_severity(Warn))
}
