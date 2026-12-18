import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, optional_facts_in_pipe}

/// The Dream standards, with `Api.OptionalFactsInPipe` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(optional_facts_in_pipe() |> set_severity(Off))
}
