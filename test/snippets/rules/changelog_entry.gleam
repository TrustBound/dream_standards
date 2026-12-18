import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{changelog_entry, create_dream_standards}

/// The Dream standards, with `Docs.ChangelogEntry` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(changelog_entry() |> set_severity(Off))
}
