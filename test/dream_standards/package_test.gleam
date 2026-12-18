//// The rule package: its rules, their severity, their links into the text
//// and their whys from the text.

import dream_quality.{
  get_link, get_name, get_package_rules, get_part_guidances, get_reader_steps,
  get_severity, get_why, is_reader_check,
}
import dream_quality/severity
import dream_standards.{
  commit_sections, create_dream_standards, dependency_levels,
  forbidden_development_dependencies, humor_in_note, look_for_existing,
  no_error_discard, no_module_prefix, no_nested_case, reason_in_why,
  title_names_subject,
}
import dream_test/matchers.{be_equal, contain, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/standard_text.{
  count_why_sentences, get_heading_anchors, get_missing_anchors,
  get_missing_sentences, get_missing_why_sentences, read_package_version,
}
import gleam/list.{filter, length, map, repeat}
import gleam/option.{Some}

pub fn tests() {
  describe("the rule package of the standards", [
    it(
      "gives each rule that Dream Quality can prove, in the order of the text",
      fn() {
        // Arrange
        let package = create_dream_standards()

        // Act
        let names = map(get_package_rules(package), get_name)

        // Assert
        names
        |> should
        |> be_equal([
          "Lint.BannedCalls", "Functions.LookForExisting",
          "Types.NoPairedOptions", "Lint.NoNestedCase", "Lint.NoAnonymousLogic",
          "Lint.NoKeptCapture", "Functions.FewPaths",
          "Lint.NoHiddenUnusedParameter", "Lint.NoPanic", "Lint.NoLetAssert",
          "Lint.NoAssert", "Lint.NoTodo", "Lint.NoEcho", "Naming.NoModulePrefix",
          "Naming.NoPropertyWithoutGet", "Naming.BannedWords",
          "Naming.BannedFirstWords", "Imports.NoNeedlessQualification",
          "Modules.NoModuleAndFolder", "Modules.InternalFolders",
          "Modules.Order", "Lint.NoErrorDiscard", "Lint.NoDroppedError",
          "Lint.NoInspectedError", "Functions.NoFixedOption",
          "Functions.NoFixedText", "Imports.Forbidden", "Tests.NoLostAssertion",
          "Tests.NoComparedBool", "Tests.OneMatcherPerFile",
          "Tests.TestFileForModule", "Docs.ModuleDoc", "Docs.FunctionDoc",
          "Docs.TypeDoc", "Docs.ConstructorDoc", "Docs.ConstantDoc",
          "Docs.FunctionExample", "Git.CommitTitle", "Git.CommitSections",
          "Git.CommitSectionOrder", "Git.EmptyCommitSection",
          "Git.TextBeforeSections", "Git.BlankLineAfterTitle", "Git.ReasonInWhy",
          "Git.TitleNamesSubject", "Git.HumorInNote", "Imports.DependencyLevels",
          "Imports.ForbiddenDevelopmentDependencies",
        ])
        |> or_fail_with("Expected the 48 rules of the package")
      },
    ),
    it("makes each rule an error", fn() {
      // Arrange
      let package = create_dream_standards()

      // Act
      let severities = map(get_package_rules(package), get_severity)

      // Assert
      severities
      |> should
      |> be_equal(repeat(severity.Error, 48))
      |> or_fail_with("Expected each rule to be an error")
    }),
    it("links each rule to the text at the version of the package", fn() {
      // Arrange
      let page =
        "https://github.com/TrustBound/dream_standards/blob/"
        <> read_package_version()
        <> "/DREAM_ECOSYSTEM_STANDARDS.md"

      // Act
      let links = map(get_package_rules(create_dream_standards()), get_link)

      // Assert
      links
      |> should
      |> be_equal([
        Some(page <> "#22-explicit-is-better-than-implicit"),
        Some(page <> "#23-simple-is-better-than-clever"),
        Some(page <> "#24-make-the-wrong-state-impossible"),
        Some(page <> "#31-never-nest-case"),
        Some(page <> "#32-no-closures-or-anonymous-functions-in-src"),
        Some(page <> "#32-no-closures-or-anonymous-functions-in-src"),
        Some(page <> "#33-one-job-for-each-function"),
        Some(page <> "#36-no-warnings"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#42-do-not-repeat-the-module-name"),
        Some(page <> "#42-do-not-repeat-the-module-name"),
        Some(page <> "#43-full-words"),
        Some(page <> "#48-when-no-prefix-fits"),
        Some(page <> "#51-import-names-unqualified"),
        Some(page <> "#53-split-by-responsibility-never-by-length"),
        Some(page <> "#54-hidden-code-goes-under-internal"),
        Some(page <> "#55-order-in-a-file"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#64-an-error-becomes-text-only-at-a-system-boundary"),
        Some(page <> "#83-build-with-a-pipe-end-with-one-call"),
        Some(page <> "#88-pass-values-not-names-in-text"),
        Some(page <> "#91-test-as-a-user"),
        Some(page <> "#92-each-test-is-written-out"),
        Some(page <> "#94-every-assertion-is-a-matcher"),
        Some(page <> "#95-a-custom-matcher-has-its-own-file"),
        Some(page <> "#96-where-test-code-goes"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#126-dependencies-point-down"),
        Some(page <> "#126-dependencies-point-down"),
      ])
      |> or_fail_with("Expected each link to name its rule in the text")
    }),
    it("links each rule to a heading that the text has", fn() {
      // Arrange
      let rules = get_package_rules(create_dream_standards())

      // Act
      let missing = get_missing_anchors(rules)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected the heading of each link in the text")
    }),
    it("gives each rule a why from the text", fn() {
      // Arrange
      let rules = get_package_rules(create_dream_standards())

      // Act
      let missing = get_missing_why_sentences(rules)

      // Assert
      missing
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each sentence of each why in the text")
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
    it("gives each heading of a commit its guidance from 12.1", fn() {
      // Arrange
      let rule = commit_sections()

      // Act
      let guidances = get_part_guidances(rule)

      // Assert
      guidances
      |> should
      |> be_equal([
        #(
          "## Why This Change Was Made",
          "The reason for the change. The diff already shows what changed.",
        ),
        #("## What Was Changed", "Each change, one per line."),
        #(
          "## Note to Future Engineer",
          "The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.",
        ),
      ])
      |> or_fail_with("Expected a guidance for each of the three headings")
    }),
    it("leaves the parts of 2.3 and 12.1 that no tool proves to a reader", fn() {
      // Arrange
      let rules = [
        look_for_existing(),
        reason_in_why(),
        title_names_subject(),
        humor_in_note(),
      ]

      // Act
      let checks = map(rules, is_reader_check)

      // Assert
      checks
      |> should
      |> be_equal([True, True, True, True])
      |> or_fail_with("Expected four checks of a reader")
    }),
    it("gives each check of a reader the steps to do it", fn() {
      // Arrange
      let rules = [
        look_for_existing(),
        reason_in_why(),
        title_names_subject(),
        humor_in_note(),
      ]

      // Act
      let counts = map(map(rules, get_reader_steps), length)

      // Assert
      counts
      |> should
      |> be_equal([3, 2, 3, 3])
      |> or_fail_with("Expected the steps of each check")
    }),
    it("makes no rule that a tool proves a check of a reader", fn() {
      // Arrange
      let rules = get_package_rules(create_dream_standards())

      // Act
      let names = map(filter(rules, is_reader_check), get_name)

      // Assert
      names
      |> should
      |> be_equal([
        "Functions.LookForExisting",
        "Git.ReasonInWhy",
        "Git.TitleNamesSubject",
        "Git.HumorInNote",
      ])
      |> or_fail_with("Expected only the checks of 2.3 and 12.1 for a reader")
    }),
    it("keeps each why to two sentences at most", fn() {
      // Arrange
      let rules = get_package_rules(create_dream_standards())

      // Act
      let counts = map(rules, count_why_sentences)

      // Assert
      counts
      |> should
      |> be_equal([
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        2,
        1,
        2,
        1,
        1,
        2,
        1,
        1,
        0,
        2,
        2,
        2,
        2,
        2,
        2,
        1,
        1,
        1,
        1,
        1,
        2,
        2,
        2,
        2,
        1,
        1,
        2,
        2,
        2,
        2,
        0,
        2,
        1,
        2,
        2,
        2,
      ])
      |> or_fail_with("Expected a why of one or two sentences")
    }),
  ])
}
