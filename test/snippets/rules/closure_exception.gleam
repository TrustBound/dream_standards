import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{closure_exception, create_dream_standards}

/// The Dream standards, for a team that reviews its closures in another
/// way.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(closure_exception() |> set_severity(Off))
}
