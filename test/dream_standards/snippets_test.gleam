//// The code blocks of the docs: the changes of a team give the standards
//// that the text says, and the Git lines name the commit of Dream Quality
//// that the package uses. `.github/scripts/check-init.sh` compares
//// `test/snippets/our_standards.gleam` with the file that `init` writes.

import dream_quality/standards.{get_rules}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/package_toml.{read_requirement_line}
import fixtures/rule_summary.{format_rule}
import gleam/list
import snippets/team_changes

pub fn tests() {
  describe("the code blocks of the docs", [
    it("keeps each change of a team to the rules of the package", fn() {
      // Arrange
      let standards = team_changes.get_standards()

      // Act
      let rules = list.map(get_rules(standards), format_rule)

      // Assert
      rules
      |> should
      |> be_equal([
        "Exceptions.NoReason: error",
        "Exceptions.UnknownRule: error",
        "Exceptions.Repeated: error",
        "Exceptions.Unused: error",
        "Lint.NoNestedCase: warn",
        "Lint.NoErrorDiscard: error, exclude test/**",
        "Naming.NoModulePrefix: off",
        "Imports.DependencyLevels: off",
        "Imports.ForbiddenDevelopmentDependencies: off",
      ])
      |> or_fail_with("Expected the changes of the team")
    }),
    it("names the same commit of Dream Quality as the package", fn() {
      // Arrange
      let package_line =
        read_requirement_line(path: "gleam.toml", name: "dream_quality")

      // Act
      let docs_line =
        read_requirement_line(
          path: "test/snippets/git_dependencies.toml",
          name: "dream_quality",
        )

      // Assert
      docs_line
      |> should
      |> be_equal(package_line)
      |> or_fail_with("Expected the docs to name the commit of gleam.toml")
    }),
  ])
}
