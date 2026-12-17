//// The rule package: its rules, their severity, their links into the text
//// and their whys from the text.

import dream_quality.{
  get_link, get_name, get_package_rules, get_severity, get_why,
}
import dream_quality/severity
import dream_standards.{
  create_dream_standards, dependency_levels, forbidden_development_dependencies,
  no_error_discard, no_module_prefix, no_nested_case,
}
import dream_test/matchers.{be_equal, contain, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/standard_text.{
  count_why_sentences, get_heading_anchors, get_missing_sentences,
  read_package_version,
}
import gleam/list
import gleam/option.{Some}

pub fn tests() {
  describe("the rule package of the standards", [
    it(
      "gives each rule that Dream Quality can prove, in the order of the text",
      fn() {
        // Arrange
        let package = create_dream_standards()

        // Act
        let names = list.map(get_package_rules(package), get_name)

        // Assert
        names
        |> should
        |> be_equal([
          "Lint.NoNestedCase", "Lint.NoErrorDiscard", "Naming.NoModulePrefix",
          "Imports.DependencyLevels", "Imports.ForbiddenDevelopmentDependencies",
        ])
        |> or_fail_with("Expected the five rules of the package")
      },
    ),
    it("makes each rule an error", fn() {
      // Arrange
      let package = create_dream_standards()

      // Act
      let severities = list.map(get_package_rules(package), get_severity)

      // Assert
      severities
      |> should
      |> be_equal(list.repeat(severity.Error, 5))
      |> or_fail_with("Expected each rule to be an error")
    }),
    it("links each rule to the text at the version of the package", fn() {
      // Arrange
      let page =
        "https://github.com/TrustBound/dream_standards/blob/"
        <> read_package_version()
        <> "/DREAM_ECOSYSTEM_STANDARDS.md"

      // Act
      let links =
        list.map(get_package_rules(create_dream_standards()), get_link)

      // Assert
      links
      |> should
      |> be_equal([
        Some(page <> "#31-never-nest-case"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#42-do-not-repeat-the-module-name"),
        Some(page <> "#126-dependencies-point-down"),
        Some(page <> "#126-dependencies-point-down"),
      ])
      |> or_fail_with("Expected each link to name its rule in the text")
    }),
    it("links to a heading of 3.1 that the text has", fn() {
      // Arrange
      let anchor = "31-never-nest-case"

      // Act
      let anchors = get_heading_anchors()

      // Assert
      anchors
      |> should
      |> contain(anchor)
      |> or_fail_with("Expected the heading of 3.1 in the text")
    }),
    it("links to a heading of 6.1 that the text has", fn() {
      // Arrange
      let anchor = "61-never-drop-a-reason"

      // Act
      let anchors = get_heading_anchors()

      // Assert
      anchors
      |> should
      |> contain(anchor)
      |> or_fail_with("Expected the heading of 6.1 in the text")
    }),
    it("links to a heading of 4.2 that the text has", fn() {
      // Arrange
      let anchor = "42-do-not-repeat-the-module-name"

      // Act
      let anchors = get_heading_anchors()

      // Assert
      anchors
      |> should
      |> contain(anchor)
      |> or_fail_with("Expected the heading of 4.2 in the text")
    }),
    it("links to a heading of 12.6 that the text has", fn() {
      // Arrange
      let anchor = "126-dependencies-point-down"

      // Act
      let anchors = get_heading_anchors()

      // Assert
      anchors
      |> should
      |> contain(anchor)
      |> or_fail_with("Expected the heading of 12.6 in the text")
    }),
    it("gives the nested case rule a why from the text", fn() {
      // Arrange
      let assert Some(why) = get_why(no_nested_case())

      // Act
      let missing = get_missing_sentences(why)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of the why in the text")
    }),
    it("gives the dropped reason rule a why from the text", fn() {
      // Arrange
      let assert Some(why) = get_why(no_error_discard())

      // Act
      let missing = get_missing_sentences(why)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of the why in the text")
    }),
    it("gives the module name rule a why from the text", fn() {
      // Arrange
      let assert Some(why) = get_why(no_module_prefix())

      // Act
      let missing = get_missing_sentences(why)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of the why in the text")
    }),
    it("gives the levels rule a why from the text", fn() {
      // Arrange
      let assert Some(why) = get_why(dependency_levels())

      // Act
      let missing = get_missing_sentences(why)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of the why in the text")
    }),
    it("gives the rule of the tools a why from the text", fn() {
      // Arrange
      let assert Some(why) = get_why(forbidden_development_dependencies())

      // Act
      let missing = get_missing_sentences(why)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of the why in the text")
    }),
    it("keeps each why to two sentences at most", fn() {
      // Arrange
      let rules = get_package_rules(create_dream_standards())

      // Act
      let counts = list.map(rules, count_why_sentences)

      // Assert
      counts
      |> should
      |> be_equal([2, 2, 1, 2, 2])
      |> or_fail_with("Expected a why of one or two sentences")
    }),
  ])
}
