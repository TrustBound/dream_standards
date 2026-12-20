//// The Gleam blocks of the text of the standards, as samples for the test
//// kit of Dream Quality. A block is a counterexample when the last line of
//// text before it starts with ❌. A block right after another block has the
//// verdict of that block. Every other block is correct.
////
//// Each block is one file. A block that imports Dream Test is a test file.
//// A block after a line that names its module, such as "in
//// `router.gleam`", is that module. Every other block is the module `shop`.

import dream_quality.{type Rule, get_link, get_name, get_why}
import dream_quality/sample.{type Sample, add_file, create_sample}
import gleam/int.{to_string}
import gleam/list.{count, filter, filter_map, flat_map, fold, map, reverse}
import gleam/option.{None, Some}
import gleam/string.{
  concat, drop_end, drop_start, ends_with, join, lowercase, replace, split,
  split_once, starts_with, to_graphemes,
}
import simplifile.{read}

/// What the text says about a block.
pub type Verdict {
  /// The block follows the standards.
  Correct
  /// The block shows code that breaks the standards.
  Counterexample
}

/// One Gleam block of the text.
pub type Block {
  Block(
    section: String,
    number: Int,
    verdict: Verdict,
    module: String,
    source: String,
  )
}

type Last {
  Prose(line: String)
  AfterBlock
  Start
}

type State {
  State(
    section: String,
    last: Last,
    verdict: Verdict,
    module: String,
    fence: String,
    is_gleam: Bool,
    lines: List(String),
    blocks: List(Block),
  )
}

/// The path of the text, from the root of the package.
pub const text_path = "DREAM_ECOSYSTEM_STANDARDS.md"

/// The text of the standards.
pub fn read_text() -> String {
  let assert Ok(text) = read(text_path)
  text
}

/// Each Gleam block of the text, in its order.
pub fn get_blocks() -> List(Block) {
  let start =
    State(
      section: "",
      last: Start,
      verdict: Correct,
      module: "shop",
      fence: "",
      is_gleam: False,
      lines: [],
      blocks: [],
    )
  let end = read_lines(split(read_text(), "\n"), start)
  reverse(end.blocks)
}

/// A sample with each block of the text that has this verdict.
pub fn create_verdict_sample(verdict: Verdict) -> Sample {
  get_blocks()
  |> filter(has_verdict(_, verdict))
  |> create_blocks_sample
}

/// A sample with the blocks of one section that have this verdict.
pub fn create_section_sample(section: String, verdict: Verdict) -> Sample {
  get_blocks()
  |> filter(has_verdict(_, verdict))
  |> filter(is_in_section(_, section))
  |> create_blocks_sample
}

/// Says if the text shows the block as a counterexample.
pub fn is_counterexample(block: Block) -> Bool {
  block.verdict == Counterexample
}

/// The path of a block in a sample, such as `src/s4_2_1/router.gleam`.
pub fn get_block_path(block: Block) -> String {
  let folder =
    "s" <> replace(block.section, ".", "_") <> "_" <> to_string(block.number)
  case string.contains(block.source, "import dream_test") {
    True -> "test/" <> folder <> "/" <> block.module <> "_test.gleam"
    False -> "src/" <> folder <> "/" <> block.module <> ".gleam"
  }
}

/// The anchor of each `##` and `###` heading of the text, as GitHub makes
/// it: `31-never-nest-case` for "3.1 Never nest `case`".
pub fn get_heading_anchors() -> List(String) {
  read_text()
  |> split("\n")
  |> filter_map(get_heading)
  |> map(create_anchor)
}

/// The sentences of a why that are not in the text. Case, `**` and the
/// backticks do not count.
pub fn get_missing_sentences(why: String) -> List(String) {
  let text = normalize(read_text())
  why
  |> split(". ")
  |> map(normalize)
  |> filter(is_missing(_, text))
}

/// The anchor of each link of the rules that no heading of the text has.
/// A rule with no link counts as a missing anchor too.
pub fn get_missing_anchors(rules: List(Rule)) -> List(String) {
  let anchors = get_heading_anchors()
  rules
  |> map(get_link_anchor)
  |> filter(is_unknown_anchor(_, anchors))
}

/// The sentences of the whys of the rules that are not in the text. A rule
/// with no why has nothing to miss.
pub fn get_missing_why_sentences(rules: List(Rule)) -> List(String) {
  flat_map(rules, get_missing_rule_sentences)
}

/// The first name in each row of the table under a heading of the text,
/// such as `find_` for the row of `find_` in 4.1. The heading is the text
/// after `### `, such as "4.1".
pub fn get_table_prefixes(heading: String) -> List(String) {
  let assert Ok(#(_, rest)) = split_once(read_text(), "\n### " <> heading)
  let assert Ok(#(section, _)) = split_once(rest, "\n### ")
  section
  |> split("\n")
  |> filter_map(get_row_prefix)
}

/// The version in `gleam.toml`.
pub fn read_package_version() -> String {
  let assert Ok(toml) = read("gleam.toml")
  let assert Ok(#(_, rest)) = split_once(toml, "\nversion = \"")
  let assert Ok(#(version, _)) = split_once(rest, "\"")
  version
}

/// The number of sentences in the why of a rule, and 0 with no why.
pub fn count_why_sentences(rule: Rule) -> Int {
  case get_why(rule) {
    Some(why) -> list.length(split(why, ". "))
    None -> 0
  }
}

fn has_verdict(block: Block, verdict: Verdict) -> Bool {
  block.verdict == verdict
}

fn is_in_section(block: Block, section: String) -> Bool {
  block.section == section
}

fn create_blocks_sample(blocks: List(Block)) -> Sample {
  let assert [first, ..rest] = blocks
  fold(
    rest,
    create_sample(path: get_block_path(first), source: first.source),
    add_block,
  )
  |> add_file(path: "gleam.toml", source: examples_package)
}

/// The gleam.toml of the sample. The rules of hidden modules read it, as
/// rule 5.4 says: with no line `internal_modules`, the hidden modules are
/// the ones under `src/<package>/internal/`. No example of the standard is
/// a hidden module, and each one is in a folder of its own section.
const examples_package = "name = \"examples\"\n"

fn add_block(sample: Sample, block: Block) -> Sample {
  add_file(sample:, path: get_block_path(block), source: block.source)
}

fn read_lines(lines: List(String), state: State) -> State {
  case lines {
    [] -> state
    [line, ..rest] -> read_lines(rest, read_line(line, state))
  }
}

fn read_line(line: String, state: State) -> State {
  case state.fence {
    "" -> read_text_line(line, state)
    fence if line == fence -> close_block(state)
    _ -> State(..state, lines: [line, ..state.lines])
  }
}

fn read_text_line(line: String, state: State) -> State {
  case line {
    "### " <> heading -> State(..state, section: get_number(heading))
    "## " <> heading -> State(..state, section: get_number(heading))
    "```" <> _ -> open_block(line, state)
    "" -> state
    _ -> State(..state, last: Prose(line))
  }
}

fn get_number(heading: String) -> String {
  let assert [number, ..] = split(heading, " ")
  case ends_with(number, ".") {
    True -> drop_end(number, 1)
    False -> number
  }
}

fn open_block(line: String, state: State) -> State {
  let fence = get_fence(line, "")
  let language = drop_start(line, string.length(fence))
  State(..state, fence:, is_gleam: language == "gleam", lines: [])
  |> set_block_place
}

/// The verdict and the module of a new block, from the line before it.
fn set_block_place(state: State) -> State {
  case state.last {
    AfterBlock -> state
    Prose(line:) ->
      State(..state, verdict: get_verdict(line), module: get_module(line))
    Start -> State(..state, verdict: Correct, module: "shop")
  }
}

fn get_fence(line: String, fence: String) -> String {
  case line {
    "`" <> rest -> get_fence(rest, fence <> "`")
    _ -> fence
  }
}

fn get_verdict(line: String) -> Verdict {
  case starts_with(line, "❌") {
    True -> Counterexample
    False -> Correct
  }
}

fn get_module(line: String) -> String {
  case split_once(line, "in `") {
    Ok(#(_, rest)) -> get_module_before_extension(rest)
    Error(Nil) -> "shop"
  }
}

fn get_module_before_extension(text: String) -> String {
  case split_once(text, ".gleam`") {
    Ok(#(module, _)) -> module
    Error(Nil) -> "shop"
  }
}

fn close_block(state: State) -> State {
  let state = State(..state, fence: "", last: AfterBlock)
  case state.is_gleam {
    True -> State(..state, blocks: [create_block(state), ..state.blocks])
    False -> state
  }
}

fn create_block(state: State) -> Block {
  Block(
    section: state.section,
    number: count_section_blocks(state.blocks, state.section) + 1,
    verdict: state.verdict,
    module: state.module,
    source: join(reverse(state.lines), "\n") <> "\n",
  )
}

fn count_section_blocks(blocks: List(Block), section: String) -> Int {
  count(blocks, is_in_section(_, section))
}

fn get_heading(line: String) -> Result(String, Nil) {
  case line {
    "### " <> heading -> Ok(heading)
    "## " <> heading -> Ok(heading)
    _ -> Error(Nil)
  }
}

fn create_anchor(heading: String) -> String {
  lowercase(heading)
  |> to_graphemes
  |> filter(is_anchor_grapheme)
  |> concat
  |> replace(" ", "-")
}

fn is_anchor_grapheme(grapheme: String) -> Bool {
  string.contains("abcdefghijklmnopqrstuvwxyz0123456789 -_", grapheme)
}

fn normalize(text: String) -> String {
  text
  |> lowercase
  |> replace("**", "")
  |> replace("`", "")
}

fn is_missing(sentence: String, text: String) -> Bool {
  !string.contains(text, sentence)
}

fn get_link_anchor(rule: Rule) -> String {
  case get_link(rule) {
    Some(link) -> get_anchor_of_link(link)
    None -> "no link: " <> get_name(rule)
  }
}

fn get_anchor_of_link(link: String) -> String {
  case split_once(link, "#") {
    Ok(#(_, anchor)) -> anchor
    Error(Nil) -> "no anchor: " <> link
  }
}

fn is_unknown_anchor(anchor: String, anchors: List(String)) -> Bool {
  !list.contains(anchors, anchor)
}

fn get_missing_rule_sentences(rule: Rule) -> List(String) {
  case get_why(rule) {
    Some(why) -> get_missing_sentences(why)
    None -> []
  }
}

fn get_row_prefix(line: String) -> Result(String, Nil) {
  case starts_with(line, "| `") {
    True -> get_first_name(drop_start(line, 3))
    False -> Error(Nil)
  }
}

fn get_first_name(row: String) -> Result(String, Nil) {
  case split_once(row, "`") {
    Ok(#(name, _)) -> Ok(name)
    Error(Nil) -> Error(Nil)
  }
}
