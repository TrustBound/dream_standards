import dream_quality.{set_severity}
import dream_quality/severity.{Warn}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{banned_words, create_dream_standards}

/// The Dream standards, with `Naming.BannedWords` as a warning.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(banned_words() |> set_severity(Warn))
}
