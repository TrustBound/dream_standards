import dream_quality.{set_exclude}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, no_inspected_error}

/// The Dream standards, where the command line is a system boundary.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_inspected_error() |> set_exclude(["src/cli/**"]))
}
