//// The code blocks of the docs: the changes of a team give the standards
//// that the text says, and the Git lines name the commit of Dream Quality
//// that the package uses. `.github/scripts/check-init.sh` compares
//// `test/snippets/our_standards.gleam` with the file that `init` writes.

import dream_quality/standards.{get_rules}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/package_toml.{read_requirement_line}
import fixtures/rule_summary.{format_rule}
import gleam/list.{map}
import snippets/team_changes.{create_shop_standards}

pub fn tests() {
  describe("the code blocks of the docs", [
    it("keeps each change of a team to the rules of the package", fn() {
      // Arrange
      let standards = create_shop_standards()

      // Act
      let rules = map(get_rules(standards), format_rule)

      // Assert
      rules
      |> should
      |> be_equal([
        "Exceptions.NoReason: error",
        "Exceptions.UnknownRule: error",
        "Exceptions.Repeated: error",
        "Exceptions.Unused: error",
        "Lint.BannedCalls: error, include src/**",
        "Functions.LookForExisting: error",
        "Types.NoPairedOptions: error",
        "Lint.NoNestedCase: warn",
        "Lint.NoAnonymousLogic: error, include src/**",
        "Lint.NoKeptCapture: error, include src/**",
        "Functions.ClosureException: error",
        "Functions.FewPaths: warn",
        "Api.NoFunctionResult: error",
        "Lint.NoHiddenUnusedParameter: error",
        "Lint.NoPanic: error, include src/**",
        "Lint.NoLetAssert: error, include src/**",
        "Lint.NoAssert: error, include src/**",
        "Lint.NoTodo: error, include src/**",
        "Lint.NoEcho: error, include src/**",
        "Naming.NoGetFromStorage: error",
        "Functions.BoolPrefix: error",
        "Naming.ListedVerb: error",
        "Naming.NoModulePrefix: off",
        "Naming.NoPropertyWithoutGet: error",
        "Naming.BannedWords: error",
        "Naming.BannedFirstWords: error",
        "Imports.NoNeedlessQualification: error",
        "Modules.NoModuleAndFolder: error",
        "Modules.InternalFolders: error",
        "Modules.HiddenOutsideInternal: error",
        "Api.NoInternalAttribute: error",
        "Modules.PartOrder: error",
        "Lint.NoErrorDiscard: error, exclude test/**",
        "Lint.NoDroppedError: error",
        "Api.NoTextError: error",
        "Api.NoNilError: error",
        "Api.SharedError: error",
        "Lint.NoInspectedError: error",
        "Api.NoHiddenType: error",
        "Functions.ClientPlace: error",
        "Functions.NoFixedOption: error",
        "Functions.NoFixedText: error",
        "Imports.ForbiddenImports: error, include test/**",
        "Tests.NoHiddenCode: error, include test/**",
        "Tests.NoLostAssertion: error",
        "Tests.NoComparedBool: error",
        "Tests.OneMatcherPerFile: error, include test/**",
        "Tests.TestFileForModule: error",
        "Tests.ArrangeActAssert: error",
        "Docs.ModuleDoc: error",
        "Docs.FunctionDoc: error",
        "Docs.TypeDoc: error",
        "Docs.ConstructorDoc: error",
        "Docs.ConstantDoc: error",
        "Docs.FunctionExample: error",
        "Docs.ReadmeMissingSection: error",
        "Docs.ReadmeExtraSection: error",
        "Docs.ReadmeSectionOrder: error",
        "Docs.FenceLanguage: error",
        "Docs.GuideContents: error",
        "Erlang.NoAnonymousFun: error",
        "Git.CommitTitle: error",
        "Git.CommitSections: error",
        "Git.CommitSectionOrder: error",
        "Git.EmptyCommitSection: error",
        "Git.TextBeforeSections: error",
        "Git.BlankLineAfterTitle: error",
        "Git.ReasonInWhy: error",
        "Git.TitleNamesSubject: error",
        "Git.HumorInNote: error",
        "Git.BranchPrefix: error",
        "Git.PullRequestLabel: error",
        "Files.NecessaryFiles: error",
        "Git.ForbiddenFiles: error",
        "Git.ForbiddenFilesIgnored: error",
        "Docs.ReleaseNoteMissingSection: error",
        "Imports.NoGitDependency: error",
        "Imports.NoPathDependency: error",
        "Imports.DependencyLevels: off",
        "Imports.ForbiddenDevelopmentDependencies: off",
        "Errors.NoDroppedReason: error",
        "Errors.TextAtBoundary: error",
        "Naming.FullWords: error",
        "Naming.CorrectVerb: error",
        "Naming.PluralNoun: error",
        "Naming.ValueNameOnlyMakes: error",
        "Naming.PrefixProposal: error",
        "Code.NoWarnings: error",
        "Code.Formatted: error",
        "Api.ArgumentOrder: error",
        "Api.OptionalFactsInPipe: error",
        "Api.EachFactOnce: error",
        "Api.MistakeDoesNotCompile: error",
        "Api.PublicHasUse: error",
        "Tests.WrittenOut: error",
        "Tests.NameStatesBehavior: error",
        "Tests.AssertionIsMatcher: error",
        "Tests.AttackTheCode: error",
        "Tests.FailsOnOldCode: error",
        "Tests.FullCoverage: error",
        "Docs.TestedBlock: error",
        "Docs.ChangelogEntry: error",
        "Docs.SpeakWellOfOthers: error",
        "Git.CorrectLabels: error",
        "Checklist.MissingBox: error",
        "Checklist.OpenBox: error",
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
