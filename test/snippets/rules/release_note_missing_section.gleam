import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, release_note_missing_section}

/// The Dream standards, with `Docs.ReleaseNoteMissingSection` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(release_note_missing_section() |> set_severity(Off))
}
