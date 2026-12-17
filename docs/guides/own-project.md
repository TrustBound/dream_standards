# A project of its own

Rule 12.6 of the standards names five packages that must not have the tools as development dependencies: Dream Errors, Dream Test, Dream Snippets, Dream Quality and Dream Quality Matchers. This guide checks one of them from a small Gleam project in the same repository. At the end, the package has a folder `standards/` that runs the rules on the code of the package.

## Contents

- [Why a project of its own](#why-a-project-of-its-own)
- [Make the project](#make-the-project)
- [Run it](#run-it)
- [Common pitfalls](#common-pitfalls)
- [Where to go next](#where-to-go-next)

## Why a project of its own

The tools ship with Dream Errors, and Dream Standards ships with Dream Quality. When a new major version of Dream Errors comes, each of these packages waits for another one. Then nobody can release first.

A project of its own breaks that circle. The package does not list the tools at all. The project lists them, and it never imports the package by path. So the tools in it can use an older version of Dream Errors than the code that they check.

The rule `Imports.ForbiddenDevelopmentDependencies` reports these five packages when they list a tool that must check them from outside.

## Make the project

1. Open a terminal in the root of the repository of the package.
2. Make the project, add the two packages, and let `init` write its standards:

```sh illustration
gleam new standards
cd standards
gleam add --dev dream_quality dream_standards
gleam run -m dream_quality -- init --package=dream_standards --root=..
```

`--root=..` writes `set_root("..")` into `dev/our_standards.gleam`. Then the rules check the package one folder up. `init` also writes `set_exclude(["standards/**"])`, so the rules do not check the files of the project. Keep the folder `src/` of the project: Gleam needs it to build the project.

## Run it

Run the rules from the folder `standards/`:

```sh illustration
gleam run -m our_standards
```

Add the same command to CI, in a step that runs in `standards/`.

## Common pitfalls

- **An import of the package by path.** The project must not list the package that it checks. Then the versions of Dream Errors can differ.
- **Two `manifest.toml` files.** The project has its own `gleam.toml`, `manifest.toml` and build folder. Update the tools in the project, not in the package.

## Where to go next

- [Check a package](checking-a-package.md): read a report, and change a rule.
- [Rule 12.6 in the text](../../DREAM_ECOSYSTEM_STANDARDS.md#126-dependencies-point-down): the two tables.
