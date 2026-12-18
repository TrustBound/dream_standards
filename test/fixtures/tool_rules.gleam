//// The rules of Dream Quality, read from its source in `build/packages`,
//// and the rules that the README lists as the other rules of Dream Quality.
//// The package turns a rule on, or the README says why not.

import gleam/list.{append, drop, filter, filter_map, flat_map, sort, unique}
import gleam/string.{
  compare, ends_with, slice, split, split_once, starts_with, uppercase,
}
import simplifile.{read, read_directory}

const rules_folder = "build/packages/dream_quality/src/dream_quality/rules"

const list_heading = "### The other rules of Dream Quality"

/// The name of each rule that a module of `dream_quality/rules` makes.
pub fn read_tool_rule_names() -> List(String) {
  let assert Ok(files) = read_directory(rules_folder)
  files
  |> filter(ends_with(_, ".gleam"))
  |> flat_map(read_rule_names)
  |> unique
  |> sort(compare)
}

/// The rules of the README group "The other rules of Dream Quality", one
/// for each row of its table.
pub fn read_listed_rule_names() -> List(String) {
  let assert Ok(readme) = read("README.md")
  let assert Ok(#(_, after_heading)) = split_once(readme, list_heading)
  after_heading
  |> get_group
  |> split("\n")
  |> filter_map(get_row_rule)
}

/// The names of the list that are not in the other list.
pub fn get_names_outside(
  names: List(String),
  others: List(String),
) -> List(String) {
  filter(names, is_outside(_, others))
}

/// The names that are in both lists.
pub fn get_names_inside(
  names: List(String),
  others: List(String),
) -> List(String) {
  filter(names, list.contains(others, _))
}

/// The two lists as one.
pub fn join_names(names: List(String), others: List(String)) -> List(String) {
  append(names, others)
}

fn get_group(after_heading: String) -> String {
  case split_once(after_heading, "\n### ") {
    Ok(#(group, _)) -> group
    Error(Nil) -> after_heading
  }
}

fn read_rule_names(file: String) -> List(String) {
  let assert Ok(source) = read(rules_folder <> "/" <> file)
  source
  |> split("name: \"")
  |> drop(1)
  |> filter_map(get_rule_name)
}

fn get_rule_name(rest: String) -> Result(String, Nil) {
  case split_once(rest, "\"") {
    Ok(#(name, _)) -> check_rule_name(name)
    Error(Nil) -> Error(Nil)
  }
}

/// A rule name is `Area.Name`: a capital first, a dot, and no space or `/`.
/// A setting value such as `dream_test/types.MatchResult` is not one.
fn check_rule_name(name: String) -> Result(String, Nil) {
  case has_rule_form(name) {
    True -> Ok(name)
    False -> Error(Nil)
  }
}

fn has_rule_form(name: String) -> Bool {
  let checks = [
    string.contains(name, "."),
    !string.contains(name, " "),
    !string.contains(name, "/"),
    starts_with_capital(name),
  ]
  !list.contains(checks, False)
}

fn starts_with_capital(name: String) -> Bool {
  let first = slice(name, 0, 1)
  uppercase(first) == first
}

fn get_row_rule(line: String) -> Result(String, Nil) {
  case starts_with(line, "| `") {
    True -> get_first_code(line)
    False -> Error(Nil)
  }
}

fn get_first_code(line: String) -> Result(String, Nil) {
  case split(line, "`") {
    [_, name, ..] -> Ok(name)
    _ -> Error(Nil)
  }
}

fn is_outside(name: String, others: List(String)) -> Bool {
  !list.contains(others, name)
}
