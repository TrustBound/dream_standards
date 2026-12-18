import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{blank_line_after_title, create_dream_standards}

/// The Dream standards, for a team whose tool writes the body itself.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(blank_line_after_title() |> set_severity(Off))
}
