# Agents

<!-- dream_quality:agents:start dream_standards -->

Follow these rules in each change to the package `dream_standards`. `gleam run -m our_standards` checks the first list.

- `Exceptions.NoReason`: A nolint comment gives its reason after --.
- `Exceptions.UnknownRule`: A nolint comment names a rule of the run.
- `Exceptions.Repeated`: A nolint comment does not repeat another for the same rule and line.
- `Exceptions.Unused`: A nolint comment covers a problem of its rule.
- `Lint.BannedCalls`: The code calls no function on the list. `calls` is `persistent_term:put; erlang:put; application:set_env`. Only in `src/**`.
- `Types.NoPairedOptions`: No two Option fields of a private or opaque type are both set or both empty at each place that builds it.
- `Lint.NoNestedCase`: Cases are nested at most `max_depth` levels deep. `max_depth` is `1`.
- `Lint.NoAnonymousLogic`: The body of an anonymous function is one call. Only in `src/**`.
- `Lint.NoKeptCapture`: A capture goes straight to a function. Only in `src/**`.
- `Functions.FewPaths`: A function has at most `max_paths` paths, unless its whole body is one case with no branch in its subject, and each branch is one expression with no case and no block. `max_paths` is `2`.
- `Lint.NoHiddenUnusedParameter`: A private function that the module only calls has no _ parameter.
- `Lint.NoPanic`: The code has no panic. Only in `src/**`.
- `Lint.NoLetAssert`: The code has no let assert. Only in `src/**`.
- `Lint.NoAssert`: The code has no assert. Only in `src/**`.
- `Lint.NoTodo`: The code has no todo. Only in `src/**`.
- `Lint.NoEcho`: The code has no echo. Only in `src/**`.
- `Naming.NoModulePrefix`: A public function name does not start with the module name.
- `Naming.NoPropertyWithoutGet`: A function that reads a field starts with get_.
- `Naming.BannedWords`: No name has a banned word. `words` is `ctx; req; res; cfg; msg; val; db; conn; args; err; idx; acc`.
- `Naming.BannedFirstWords`: No function name starts with a banned word. `words` is `do; manage`.
- `Imports.NoNeedlessQualification`: A name is qualified only when it clashes.
- `Modules.NoModuleAndFolder`: No name is both a public module and a public folder.
- `Modules.InternalFolders`: A hidden module is in the folder of its job.
- `Modules.Order`: The parts of a file are in the order of `order`. `order` is `imports; types; public_functions; private_functions`.
- `Lint.NoErrorDiscard`: A case directly on a call names the reason of each Error.
- `Lint.NoDroppedError`: No function of gleam/result or gleam/option drops an error of a known type that a call to a public function of the package gives.
- `Lint.NoInspectedError`: No error of a known type that a call to a public function of the package gives becomes text through string.inspect.
- `Functions.NoFixedOption`: No Option parameter gets the same kind of value from each call.
- `Functions.NoFixedText`: No parameter that only picks a branch of a case gets a fixed text from each call.
- `Imports.Forbidden`: The files import no forbidden module. `modules` is `*/internal; */internal/**`. Only in `test/**`.
- `Tests.NoLostAssertion`: No test throws the result of an assertion away. `assertions` is `dream_test/matchers.or_fail_with`.
- `Tests.NoComparedBool`: No matcher of Bool gets a comparison. `matchers` is `dream_test/matchers.be_true; dream_test/matchers.be_false`. `steps` is `dream_test/matchers.should`.
- `Tests.OneMatcherPerFile`: A file has one matcher. `type_name` is `dream_test/types.MatchResult`. Only in `test/**`.
- `Tests.TestFileForModule`: Each public module with a public function has a test file.
- `Docs.ModuleDoc`: Each module in src has a //// comment.
- `Docs.FunctionDoc`: Each public function in src has a doc comment.
- `Docs.TypeDoc`: Each public type in src has a doc comment.
- `Docs.ConstructorDoc`: Each constructor of a public type in src has a doc comment.
- `Docs.ConstantDoc`: Each public constant in src has a doc comment.
- `Docs.FunctionExample`: The doc comment of each public function in src has a Gleam example.
- `Git.CommitTitle`: The title of a commit is type(scope): text. `types` is `feat; fix; docs; refactor; test; perf; build; ci; chore`. `type_case` is `exact`. `scope` is `needed`. `scopes` is empty. `scope_patterns` is empty. `breaking_mark` is `allowed`. `first_letter` is `any`.
  - The title names the main subject of the commit. The scope is the issue number, such as DRM-123, or the part of the project when there is no issue. Add ! before the colon for a breaking change.
- `Git.CommitSections`: The text of a commit has each heading of the list. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
  - Run git config commit.cleanup scissors, so that Git keeps the ## headings.
  - `## Why This Change Was Made`: The reason for the change. The diff already shows what changed.
  - `## What Was Changed`: Each change, one per line.
  - `## Note to Future Engineer`: The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.
- `Git.CommitSectionOrder`: The headings of a commit come in the order of the template. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.EmptyCommitSection`: Each section of a commit holds text. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.TextBeforeSections`: The body of a commit starts with a heading of the template. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.BlankLineAfterTitle`: An empty line stands between the title and the body.
- `Imports.DependencyLevels`: Each package under `[dependencies]` is at a lower level than the package.
  - `levels`, in order:
    1. `dream_errors`
    2. `dream_quality, dream_test, dream_snippets, dream_http_client, dream_socket_server, dream_ets, dream_json, dream_uuid, dream_config`
    3. `dream_http_server, dream_opensearch, dream_postgres, dream_standards, dream_quality_matchers`
    4. `dream, dream_mock_server, dream_model, dream_migrate`
- `Imports.ForbiddenDevelopmentDependencies`: No development dependency of a package is one that `forbidden` forbids for it.
  - `forbidden`:
    - `dream_errors: dream_test, dream_quality, dream_standards, dream_snippets`
    - `dream_test: dream_quality, dream_standards, dream_snippets`
    - `dream_snippets: dream_quality, dream_standards`
    - `dream_quality: dream_standards`
    - `dream_quality_matchers: dream_standards`

No tool checks these rules. Do each check before you commit.
- `Functions.LookForExisting`: A new function does a job that no function of the package does yet.
  1. For each function that the change adds, say in one sentence what it does.
  2. Search the package for a function that already does that job, also under another name.
  3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.
  - Good: Each new function does a job that no other function does, and two bodies that are the same state two different facts.
  - If not: Call the function that exists, and delete the new one.
- `Git.ReasonInWhy`: The section Why This Change Was Made gives the reason, not the diff again.
  1. Read the section ## Why This Change Was Made of each commit.
  2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.
  - Good: Each line gives a reason that the diff does not show.
  - If not: Write the problem that the change solves, or the need that it meets.
- `Git.TitleNamesSubject`: The title of a commit names its main subject.
  1. Read the title of each commit next to the titles of the commits before it.
  2. Ask whether the title alone tells this commit from each other one.
  3. Read the diff, and ask whether the title is true of it.
  - Good: The title names the main subject, and the diff does what it says.
  - If not: Name the main subject of the change in the title.
- `Git.HumorInNote`: Humor is only in the note, and never about a person, a project or a tool.
  1. Read each section of the message of each commit, and find each joke.
  2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
  3. Check that no joke is about a person, a project or a tool.
  - Good: Each joke is in the note, after the fact, and laughs with the reader.
  - If not: Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.

The pull request has a box for each check of the second list. Tick each box after you do its check.

<!-- dream_quality:agents:end dream_standards -->
