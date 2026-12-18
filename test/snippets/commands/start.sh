gleam run -m dream_quality -- init --package=dream_standards
gleam run -m our_standards -- baseline record Imports.NoGitDependency
gleam run -m our_standards
