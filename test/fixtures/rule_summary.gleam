//// A rule as one line of text, so that a test can compare the rules of a
//// run with one assertion.

import dream_quality.{
  type Rule, get_exclude, get_include, get_name, get_severity,
}
import dream_quality/severity.{Error, Off, Warn}
import gleam/string.{join}

/// The name, the severity, and the include and exclude patterns of a rule,
/// such as `"Lint.NoErrorDiscard: error, exclude test/**"`.
pub fn format_rule(rule: Rule) -> String {
  get_name(rule)
  <> ": "
  <> format_severity(rule)
  <> format_include(rule)
  <> format_exclude(rule)
}

fn format_severity(rule: Rule) -> String {
  case get_severity(rule) {
    Error -> "error"
    Warn -> "warn"
    Off -> "off"
  }
}

fn format_include(rule: Rule) -> String {
  case get_include(rule) {
    [] -> ""
    patterns -> ", include " <> join(patterns, ", ")
  }
}

fn format_exclude(rule: Rule) -> String {
  case get_exclude(rule) {
    [] -> ""
    patterns -> ", exclude " <> join(patterns, ", ")
  }
}
