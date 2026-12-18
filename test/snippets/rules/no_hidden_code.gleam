import dream_quality.{set_exclude}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, no_hidden_code}

/// The Dream standards, for a team whose fixtures call hidden code.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_hidden_code() |> set_exclude(["test/fixtures/**"]))
}
