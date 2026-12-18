# The rules of Dream Standards

`gleam run -m our_standards` writes this page from the rules of the package, with each rule, its settings, its why and the guidance of the team. A Dream repository can link here. The full text, with the rules that a person checks, is [the Dream Ecosystem Standards](DREAM_ECOSYSTEM_STANDARDS.md).

<!-- dream_quality:start -->

## Exceptions

### Exceptions.NoReason

A nolint comment gives its reason after --.

**Why?** A reviewer can only check an exception that says why the rule does not hold here.

*A problem fails the check*

### Exceptions.UnknownRule

A nolint comment names a rule of the run.

**Why?** A comment with a misspelled rule name covers nothing, and the problem that it was meant for stays.

*A problem fails the check*

### Exceptions.Repeated

A nolint comment does not repeat another for the same rule and line.

**Why?** Two reasons for one exception leave a reviewer to guess which one is true.

*A problem fails the check*

### Exceptions.Unused

A nolint comment covers a problem of its rule.

**Why?** When the code changes and the problem goes away, a comment that stays would hide the next problem on that line.

*A problem fails the check*

## Lint

### Lint.BannedCalls

The code calls no function on the list.

**Why?** If something happens, a reader can see it in the code. There is no global state, no hidden registration, no configuration that acts by itself.

*A problem fails the check · `calls` is `persistent_term:put; erlang:put; application:set_env` · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#22-explicit-is-better-than-implicit>

### Lint.NoNestedCase

Cases are nested at most `max_depth` levels deep.

**Why?** Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.

*A problem fails the check · `max_depth` is `1`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#31-never-nest-case>

### Lint.NoAnonymousLogic

The body of an anonymous function is one call.

**Why?** A closure hides what the code depends on. A named function is searchable, and it has a useful name in a stack trace.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#32-no-closures-or-anonymous-functions-in-src>

### Lint.NoKeptCapture

A capture goes straight to a function.

**Why?** Do not return a capture or keep it in a variable. Then it is a closure: the place that calls it does not show the value that it holds.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#32-no-closures-or-anonymous-functions-in-src>

### Lint.NoHiddenUnusedParameter

A private function that the module only calls has no _ parameter.

**Why?** Do not hide an unused variable with `_`. Use `_name` only when an interface that you do not control needs the parameter.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#36-no-warnings>

### Lint.NoPanic

The code has no panic.

**Why?** It stops the program of the user. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoLetAssert

The code has no let assert.

**Why?** It crashes when the value has another shape. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoAssert

The code has no assert.

**Why?** It crashes when the condition is false. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoTodo

The code has no todo.

**Why?** It crashes when somebody calls the function. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoEcho

The code has no echo.

**Why?** It is for debugging. It prints the file and the line into the program of the user, and Gleam refuses to publish it

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoErrorDiscard

A case directly on a call names the reason of each Error.

**Why?** The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#61-never-drop-a-reason>

### Lint.NoDroppedError

No function of gleam/result or gleam/option drops an error of a known type that a call to a public function of the package gives.

**Why?** The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#61-never-drop-a-reason>

### Lint.NoInspectedError

No error of a known type that a call to a public function of the package gives becomes text through string.inspect.

**Why?** Code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#64-an-error-becomes-text-only-at-a-system-boundary>

## Functions

### Functions.LookForExisting

A new function does a job that no function of the package does yet.

**Why?** Write the plainest code that does the job. Before you add a function or a concept, look for an existing one that does the job.

**How to check:**

1. For each function that the change adds, say in one sentence what it does.
2. Search the package for a function that already does that job, also under another name.
3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.

**Good:** Each new function does a job that no other function does, and two bodies that are the same state two different facts.

**If not:** Call the function that exists, and delete the new one.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#23-simple-is-better-than-clever>

### Functions.FewPaths

A function has at most `max_paths` paths, unless its whole body is one case with no branch in its subject, and each branch is one expression with no case and no block.

**Why?** A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.

*A problem fails the check · `max_paths` is `2`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#33-one-job-for-each-function>

### Functions.NoFixedOption

No Option parameter gets the same kind of value from each call.

**Why?** A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#83-build-with-a-pipe-end-with-one-call>

### Functions.NoFixedText

No parameter that only picks a branch of a case gets a fixed text from each call.

**Why?** A wrong name does not compile. A handler for a different message does not compile either.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#88-pass-values-not-names-in-text>

## Types

### Types.NoPairedOptions

No two Option fields of a private or opaque type are both set or both empty at each place that builds it.

**Why?** Choose types that cannot hold a wrong value. That is better than a check that finds the wrong value later.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#24-make-the-wrong-state-impossible>

## Naming

### Naming.NoModulePrefix

A public function name does not start with the module name.

**Why?** The module already gives the context.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#42-do-not-repeat-the-module-name>

### Naming.NoPropertyWithoutGet

A function that reads a field starts with get_.

**Why?** One rule covers every function. The name also says what it reads when it is imported unqualified.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#42-do-not-repeat-the-module-name>

### Naming.BannedWords

No name has a banned word.

**Why?** Do not shorten a name.

*A problem fails the check · `words` is `ctx; req; res; cfg; msg; val; db; conn; args; err; idx; acc`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#43-full-words>

### Naming.BannedFirstWords

No function name starts with a banned word.

**Why?** Words such as `process_`, `do_` and `manage_` say nothing, so they are not allowed.

*A problem fails the check · `words` is `do; manage`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#48-when-no-prefix-fits>

## Imports

### Imports.NoNeedlessQualification

A name is qualified only when it clashes.

**Why?** Dream code reads as a pipe of plain words. A prefix on each step is noise.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#51-import-names-unqualified>

### Imports.Forbidden

The files import no forbidden module.

**Why?** Tests call the public API, the way that a user does. They do not test private functions, and they do not call modules under `internal/`.

*A problem fails the check · `modules` is `*/internal; */internal/**` · only in `test/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#91-test-as-a-user>

### Imports.DependencyLevels

Each package under `[dependencies]` is at a lower level than the package.

**Why?** What a package ships with is at a lower level. If two packages need each other there, the levels are wrong.

*A problem fails the check · `levels` is `dream_errors; dream_quality, dream_test, dream_snippets, dream_http_client, dream_socket_server, dream_ets, dream_json, dream_uuid, dream_config; dream_http_server, dream_opensearch, dream_postgres, dream_standards, dream_quality_matchers; dream, dream_mock_server, dream_model, dream_migrate`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#126-dependencies-point-down>

### Imports.ForbiddenDevelopmentDependencies

No development dependency of a package is one that `forbidden` forbids for it.

**Why?** Without the project of its own, Dream Errors, Dream Test and the tools wait for each other at each new major version of Dream Errors. Then nobody can release first.

*A problem fails the check · `forbidden` is `dream_errors: dream_test, dream_quality, dream_standards, dream_snippets; dream_test: dream_quality, dream_standards, dream_snippets; dream_snippets: dream_quality, dream_standards; dream_quality: dream_standards; dream_quality_matchers: dream_standards`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#126-dependencies-point-down>

## Modules

### Modules.NoModuleAndFolder

No name is both a public module and a public folder.

**Why?** A name is never both a public module and a public folder.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#53-split-by-responsibility-never-by-length>

### Modules.InternalFolders

A hidden module is in the folder of its job.

**Why?** In `internal/`, each module is in the folder of its job.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#54-hidden-code-goes-under-internal>

### Modules.Order

The parts of a file are in the order of `order`.

*A problem fails the check · `order` is `imports; types; public_functions; private_functions`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#55-order-in-a-file>

## Tests

### Tests.NoLostAssertion

No test throws the result of an assertion away.

**Why?** It makes one assertion and compares exact values.

*A problem fails the check · `assertions` is `dream_test/matchers.or_fail_with`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#92-each-test-is-written-out>

### Tests.NoComparedBool

No matcher of Bool gets a comparison.

**Why?** Do not compute a `Bool` or a count and then compare it.

*A problem fails the check · `matchers` is `dream_test/matchers.be_true; dream_test/matchers.be_false` · `steps` is `dream_test/matchers.should`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#94-every-assertion-is-a-matcher>

### Tests.OneMatcherPerFile

A file has one matcher.

**Why?** Put it in `test/matchers/`, one for each file, made so that other tests can use it.

*A problem fails the check · `type_name` is `dream_test/types.MatchResult` · only in `test/**`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#95-a-custom-matcher-has-its-own-file>

### Tests.TestFileForModule

Each public module with a public function has a test file.

**Why?** Tests call the public API, the way that a user does.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#96-where-test-code-goes>

## Docs

### Docs.ModuleDoc

Each module in src has a //// comment.

**Why?** Each module starts with a `////` doc.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.FunctionDoc

Each public function in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.TypeDoc

Each public type in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.ConstructorDoc

Each constructor of a public type in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.ConstantDoc

Each public constant in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.FunctionExample

The doc comment of each public function in src has a Gleam example.

**Why?** Then give an example with its imports.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

## Git

### Git.CommitTitle

The title of a commit is type(scope): text.

**Why?** In a long list of titles, a reader can tell this commit from each other one and can find it again.

The title names the main subject of the commit. The scope is the issue number, such as DRM-123, or the part of the project when there is no issue. Add ! before the colon for a breaking change.

*A problem fails the check · `types` is `feat; fix; docs; refactor; test; perf; build; ci; chore` · `type_case` is `exact` · `scope` is `needed` · `scopes` is empty · `scope_patterns` is empty · `breaking_mark` is `allowed` · `first_letter` is `any`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.CommitSections

The text of a commit has each heading of the list.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

Run git config commit.cleanup scissors, so that Git keeps the ## headings.

- `## Why This Change Was Made`: The reason for the change. The diff already shows what changed.
- `## What Was Changed`: Each change, one per line.
- `## Note to Future Engineer`: The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.CommitSectionOrder

The headings of a commit come in the order of the template.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.EmptyCommitSection

Each section of a commit holds text.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.TextBeforeSections

The body of a commit starts with a heading of the template.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.BlankLineAfterTitle

An empty line stands between the title and the body.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.ReasonInWhy

The section Why This Change Was Made gives the reason, not the diff again.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

**How to check:**

1. Read the section ## Why This Change Was Made of each commit.
2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.

**Good:** Each line gives a reason that the diff does not show.

**If not:** Write the problem that the change solves, or the need that it meets.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.TitleNamesSubject

The title of a commit names its main subject.

**Why?** In a long list of titles, a reader can tell this commit from each other one and can find it again.

**How to check:**

1. Read the title of each commit next to the titles of the commits before it.
2. Ask whether the title alone tells this commit from each other one.
3. Read the diff, and ask whether the title is true of it.

**Good:** The title names the main subject, and the diff does what it says.

**If not:** Name the main subject of the change in the title.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.HumorInNote

Humor is only in the note, and never about a person, a project or a tool.

**Why?** A person who reads that note probably just went through some pain with this code. So laugh with the reader, never at them.

**How to check:**

1. Read each section of the message of each commit, and find each joke.
2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
3. Check that no joke is about a person, a project or a tool.

**Good:** Each joke is in the note, after the fact, and laughs with the reader.

**If not:** Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/0.1.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

## Checklist

### Checklist.MissingBox

The pull request has a box for each item of the checklist.

**Why?** The steps of the checklist reach the author only in the text of the pull request.

*A problem fails the check · `items` is `A new function does a job that no function of the package does yet.; The section Why This Change Was Made gives the reason, not the diff again.; The title of a commit names its main subject.; Humor is only in the note, and never about a person, a project or a tool.`*

### Checklist.OpenBox

Each box of the checklist in the pull request has a tick.

**Why?** A tick says that the author did the check. An open box is a check that nobody did.

*A problem fails the check · `items` is `A new function does a job that no function of the package does yet.; The section Why This Change Was Made gives the reason, not the diff again.; The title of a commit names its main subject.; Humor is only in the note, and never about a person, a project or a tool.`*

<!-- dream_quality:end -->
