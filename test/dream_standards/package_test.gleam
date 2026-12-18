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
  get_missing_sentences, get_missing_why_sentences, get_table_prefixes,
  read_package_version,
}
import fixtures/tool_rules.{
  get_names_inside, get_names_outside, join_names, read_listed_rule_names,
  read_tool_rule_names,
}
import gleam/list.{contains, filter, length, map, repeat, unique}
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
          "Lint.BannedCalls",
          "Functions.LookForExisting",
          "Types.NoPairedOptions",
          "Lint.NoNestedCase",
          "Lint.NoAnonymousLogic",
          "Lint.NoKeptCapture",
          "Functions.ClosureException",
          "Functions.FewPaths",
          "Api.NoFunctionResult",
          "Lint.NoHiddenUnusedParameter",
          "Lint.NoPanic",
          "Lint.NoLetAssert",
          "Lint.NoAssert",
          "Lint.NoTodo",
          "Lint.NoEcho",
          "Naming.NoGetFromStorage",
          "Functions.BoolPrefix",
          "Naming.NoModulePrefix",
          "Naming.NoPropertyWithoutGet",
          "Naming.BannedWords",
          "Naming.BannedFirstWords",
          "Imports.NoNeedlessQualification",
          "Modules.NoModuleAndFolder",
          "Modules.InternalFolders",
          "Modules.HiddenOutsideInternal",
          "Api.NoInternalAttribute",
          "Modules.Order",
          "Lint.NoErrorDiscard",
          "Lint.NoDroppedError",
          "Api.NoTextError",
          "Api.NoNilError",
          "Api.SharedError",
          "Lint.NoInspectedError",
          "Api.NoHiddenType",
          "Functions.ClientPlace",
          "Functions.NoFixedOption",
          "Functions.NoFixedText",
          "Imports.Forbidden",
          "Tests.NoHiddenCode",
          "Tests.NoLostAssertion",
          "Tests.NoComparedBool",
          "Tests.OneMatcherPerFile",
          "Tests.TestFileForModule",
          "Tests.ArrangeActAssert",
          "Docs.ModuleDoc",
          "Docs.FunctionDoc",
          "Docs.TypeDoc",
          "Docs.ConstructorDoc",
          "Docs.ConstantDoc",
          "Docs.FunctionExample",
          "Docs.ReadmeMissingSection",
          "Docs.ReadmeExtraSection",
          "Docs.ReadmeSectionOrder",
          "Docs.FenceLanguage",
          "Docs.GuideContents",
          "Erlang.NoAnonymousFun",
          "Git.CommitTitle",
          "Git.CommitSections",
          "Git.CommitSectionOrder",
          "Git.EmptyCommitSection",
          "Git.TextBeforeSections",
          "Git.BlankLineAfterTitle",
          "Git.ReasonInWhy",
          "Git.TitleNamesSubject",
          "Git.HumorInNote",
          "Git.BranchName",
          "Git.PullRequestLabel",
          "Files.Necessary",
          "Git.ForbiddenFiles",
          "Git.ForbiddenFilesIgnored",
          "Docs.ReleaseNoteMissingSection",
          "Imports.NoGitDependency",
          "Imports.NoPathDependency",
          "Imports.DependencyLevels",
          "Imports.ForbiddenDevelopmentDependencies",
          "Errors.NoDroppedReason",
          "Errors.TextAtBoundary",
          "Naming.FullWords",
          "Naming.CorrectVerb",
          "Naming.PluralFindNoun",
          "Naming.ValueNameOnlyMakes",
          "Naming.PrefixProposal",
          "Code.NoWarnings",
          "Code.Formatted",
          "Api.ArgumentOrder",
          "Api.OptionalFactsInPipe",
          "Api.EachFactOnce",
          "Api.MistakeDoesNotCompile",
          "Api.PublicHasUse",
          "Tests.WrittenOut",
          "Tests.NameStatesBehavior",
          "Tests.AssertionIsMatcher",
          "Tests.AttackTheCode",
          "Tests.FailsOnOldCode",
          "Tests.FullCoverage",
          "Docs.TestedBlock",
          "Docs.ChangelogEntry",
          "Docs.SpeakWellOfOthers",
          "Git.CorrectLabels",
        ])
        |> or_fail_with("Expected the 99 rules of the package")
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
      |> be_equal(repeat(severity.Error, 99))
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
        Some(page <> "#32-no-closures-or-anonymous-functions-in-src"),
        Some(page <> "#33-one-job-for-each-function"),
        Some(page <> "#35-return-values-not-functions"),
        Some(page <> "#36-no-warnings"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#37-no-panic-let-assert-assert-todo-or-echo-in-src"),
        Some(page <> "#41-functions-are-verb_noun"),
        Some(page <> "#41-functions-are-verb_noun"),
        Some(page <> "#42-do-not-repeat-the-module-name"),
        Some(page <> "#42-do-not-repeat-the-module-name"),
        Some(page <> "#43-full-words"),
        Some(page <> "#48-when-no-prefix-fits"),
        Some(page <> "#51-import-names-unqualified"),
        Some(page <> "#53-split-by-responsibility-never-by-length"),
        Some(page <> "#54-hidden-code-goes-under-internal"),
        Some(page <> "#54-hidden-code-goes-under-internal"),
        Some(page <> "#54-hidden-code-goes-under-internal"),
        Some(page <> "#55-order-in-a-file"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#62-typed-errors-only"),
        Some(page <> "#62-typed-errors-only"),
        Some(page <> "#63-packages-share-one-error-type"),
        Some(page <> "#64-an-error-becomes-text-only-at-a-system-boundary"),
        Some(page <> "#74-a-public-signature-names-only-public-types"),
        Some(page <> "#82-then-what-does-the-work-then-labels"),
        Some(page <> "#83-build-with-a-pipe-end-with-one-call"),
        Some(page <> "#88-pass-values-not-names-in-text"),
        Some(page <> "#91-test-as-a-user"),
        Some(page <> "#91-test-as-a-user"),
        Some(page <> "#92-each-test-is-written-out"),
        Some(page <> "#94-every-assertion-is-a-matcher"),
        Some(page <> "#95-a-custom-matcher-has-its-own-file"),
        Some(page <> "#96-where-test-code-goes"),
        Some(page <> "#92-each-test-is-written-out"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#101-document-every-public-item"),
        Some(page <> "#102-every-readme-has-the-same-shape"),
        Some(page <> "#102-every-readme-has-the-same-shape"),
        Some(page <> "#102-every-readme-has-the-same-shape"),
        Some(page <> "#103-every-code-block-is-tested"),
        Some(page <> "#104-guides-solve-a-problem"),
        Some(page <> "#11-processes-and-erlang-code"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#121-a-commit-message-says-why"),
        Some(page <> "#123-branches-and-pull-requests"),
        Some(page <> "#123-branches-and-pull-requests"),
        Some(page <> "#124-the-files-that-every-package-has"),
        Some(page <> "#124-the-files-that-every-package-has"),
        Some(page <> "#124-the-files-that-every-package-has"),
        Some(page <> "#125-releases"),
        Some(page <> "#125-releases"),
        Some(page <> "#125-releases"),
        Some(page <> "#126-dependencies-point-down"),
        Some(page <> "#126-dependencies-point-down"),
        Some(page <> "#61-never-drop-a-reason"),
        Some(page <> "#64-an-error-becomes-text-only-at-a-system-boundary"),
        Some(page <> "#43-full-words"),
        Some(page <> "#41-functions-are-verb_noun"),
        Some(page <> "#41-functions-are-verb_noun"),
        Some(page <> "#41-functions-are-verb_noun"),
        Some(page <> "#48-when-no-prefix-fits"),
        Some(page <> "#36-no-warnings"),
        Some(page <> "#38-format"),
        Some(page <> "#82-then-what-does-the-work-then-labels"),
        Some(page <> "#83-build-with-a-pipe-end-with-one-call"),
        Some(page <> "#84-say-each-fact-once"),
        Some(page <> "#87-a-mistake-does-not-compile"),
        Some(
          page <> "#75-nothing-is-public-without-a-use-and-a-test-is-not-a-use",
        ),
        Some(page <> "#92-each-test-is-written-out"),
        Some(page <> "#93-a-test-name-states-the-behavior-not-how-it-is-tested"),
        Some(page <> "#94-every-assertion-is-a-matcher"),
        Some(page <> "#97-try-to-make-the-code-fail"),
        Some(page <> "#97-try-to-make-the-code-fail"),
        Some(page <> "#91-test-as-a-user"),
        Some(page <> "#103-every-code-block-is-tested"),
        Some(page <> "#125-releases"),
        Some(page <> "#105-tone"),
        Some(page <> "#123-branches-and-pull-requests"),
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
    it("lists each verb adopted for Dream 3 in the table of 4.1", fn() {
      // Arrange
      let adopted = [
        "find_", "compare_", "trim_", "count_", "delete_", "omit_", "split_",
        "join_", "copy_", "apply_", "require_",
      ]

      // Act
      let prefixes = get_table_prefixes("4.1")

      // Assert
      filter(adopted, fn(verb) { !contains(prefixes, verb) })
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each adopted verb in the table of 4.1")
    }),
    it("keeps each refused verb out of the table of 4.1", fn() {
      // Arrange
      let refused = ["drop_", "keep_", "choose_", "find_all_", "find_one_"]

      // Act
      let prefixes = get_table_prefixes("4.1")

      // Assert
      filter(refused, contains(prefixes, _))
      |> should
      |> be_equal([])
      |> or_fail_with("Expected no refused verb in the table of 4.1")
    }),
    it("gives each verb of the table of 4.1 one row", fn() {
      // Act
      let prefixes = get_table_prefixes("4.1")

      // Assert
      unique(prefixes)
      |> should
      |> be_equal(prefixes)
      |> or_fail_with("Expected no verb twice in the table of 4.1")
    }),
    it("names the rows of the values that a function gives in 4.1", fn() {
      // Act
      let prefixes = get_table_prefixes("4.1")

      // Assert
      filter(["{type}_response", "{rule}"], contains(prefixes, _))
      |> should
      |> be_equal(["{type}_response", "{rule}"])
      |> or_fail_with("Expected the rows {type}_response and {rule} in 4.1")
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
        "Functions.ClosureException",
        "Git.ReasonInWhy",
        "Git.TitleNamesSubject",
        "Git.HumorInNote",
        "Errors.NoDroppedReason",
        "Errors.TextAtBoundary",
        "Naming.FullWords",
        "Naming.CorrectVerb",
        "Naming.PluralFindNoun",
        "Naming.ValueNameOnlyMakes",
        "Naming.PrefixProposal",
        "Code.NoWarnings",
        "Code.Formatted",
        "Api.ArgumentOrder",
        "Api.OptionalFactsInPipe",
        "Api.EachFactOnce",
        "Api.MistakeDoesNotCompile",
        "Api.PublicHasUse",
        "Tests.WrittenOut",
        "Tests.NameStatesBehavior",
        "Tests.AssertionIsMatcher",
        "Tests.AttackTheCode",
        "Tests.FailsOnOldCode",
        "Tests.FullCoverage",
        "Docs.TestedBlock",
        "Docs.ChangelogEntry",
        "Docs.SpeakWellOfOthers",
        "Git.CorrectLabels",
      ])
      |> or_fail_with(
        "Expected only the checks of a reader of 2.3, 12.1 and section 14",
      )
    }),
    it(
      "names each rule of Dream Quality as on or as listed with a reason",
      fn() {
        // Arrange
        let on = map(get_package_rules(create_dream_standards()), get_name)
        let known = join_names(on, read_listed_rule_names())

        // Act
        let missing = get_names_outside(read_tool_rule_names(), known)

        // Assert
        missing
        |> should
        |> be_equal([])
        |> or_fail_with(
          "Expected each rule of Dream Quality on or in the README list",
        )
      },
    ),
    it("lists no rule that the package turns on", fn() {
      // Arrange
      let on = map(get_package_rules(create_dream_standards()), get_name)

      // Act
      let both = get_names_inside(read_listed_rule_names(), on)

      // Assert
      both
      |> should
      |> be_equal([])
      |> or_fail_with("Expected no rule both on and in the README list")
    }),
    it("lists only rules that Dream Quality has", fn() {
      // Arrange
      let listed = read_listed_rule_names()

      // Act
      let unknown = get_names_outside(listed, read_tool_rule_names())

      // Assert
      unknown
      |> should
      |> be_equal([])
      |> or_fail_with("Expected each listed rule in Dream Quality")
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
        2,
        2,
        2,
        1,
        1,
        2,
        1,
        1,
        2,
        1,
        1,
        2,
        2,
        0,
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
        1,
        1,
        1,
        1,
        2,
        1,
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
        1,
        1,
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
        2,
        2,
        2,
        1,
        1,
        2,
        1,
      ])
      |> or_fail_with("Expected a why of one or two sentences")
    }),
  ])
}
