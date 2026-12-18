import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, mistake_does_not_compile}

/// The Dream standards, with `Api.MistakeDoesNotCompile` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(mistake_does_not_compile() |> set_severity(Off))
}
