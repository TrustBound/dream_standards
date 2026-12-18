import dream_quality.{set_guidance}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{commit_sections, create_dream_standards}

/// The Dream standards, with the guidance of a team that writes its
/// messages in the terminal.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(
    commit_sections()
    |> set_guidance("Write the message with git commit, not with -m."),
  )
}
