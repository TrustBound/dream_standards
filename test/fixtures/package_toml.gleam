//// The `gleam.toml` of a package, as a sample for the rules of 12.6.

import dream_quality/sample.{type Sample, create_sample}
import gleam/list
import gleam/string
import simplifile

/// A sample with the `gleam.toml` of the package `name`. It ships with
/// `gleam_stdlib` and with `dependencies`, and uses `development` for its
/// tests, under `[dev-dependencies]`.
pub fn create_toml_sample(
  name name: String,
  dependencies dependencies: List(String),
  development development: List(String),
) -> Sample {
  create_sample(
    path: "gleam.toml",
    source: format_toml(name, dependencies, development, "dev-dependencies"),
  )
}

/// The same as `create_toml_sample`, with the other name that Gleam
/// accepts for the table: `[dev_dependencies]`.
pub fn create_underscore_toml_sample(
  name name: String,
  dependencies dependencies: List(String),
  development development: List(String),
) -> Sample {
  create_sample(
    path: "gleam.toml",
    source: format_toml(name, dependencies, development, "dev_dependencies"),
  )
}

/// The line of one requirement, as the sample writes it.
pub fn format_requirement(name: String) -> String {
  name <> " = \">= 1.0.0 and < 2.0.0\""
}

fn format_toml(
  name: String,
  dependencies: List(String),
  development: List(String),
  development_table: String,
) -> String {
  ["name = \"" <> name <> "\"", "", "[dependencies]"]
  |> list.append(list.map(["gleam_stdlib", ..dependencies], format_requirement))
  |> list.append(["", "[" <> development_table <> "]"])
  |> list.append(list.map(development, format_requirement))
  |> string.join("\n")
  |> string.append("\n")
}

/// The line of the requirement `name` in the TOML file at `path`, such as
/// `dream_quality = { git = "...", ref = "..." }`.
pub fn read_requirement_line(path path: String, name name: String) -> String {
  let assert Ok(text) = simplifile.read(path)
  let assert Ok(line) =
    string.split(text, "\n")
    |> list.find(string.starts_with(_, name <> " = "))
  line
}
