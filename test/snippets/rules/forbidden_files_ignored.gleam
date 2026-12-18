import dream_quality.{set_severity}
import dream_quality/severity.{Off}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, forbidden_files_ignored}

/// The Dream standards, with `Git.ForbiddenFilesIgnored` off.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(forbidden_files_ignored() |> set_severity(Off))
}
