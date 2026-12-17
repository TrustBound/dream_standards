//// Examples from the docs of the `dream` package, in the folder `corpus`,
//// as samples for the test kit of Dream Quality.

import dream_quality/sample.{type Sample, create_sample}
import gleam/list.{drop, take}
import gleam/string.{join, split}
import simplifile.{read}

/// A sample with the lines `first` to `last` of a file of the corpus, at
/// `path`. The path gives the module name and the kind of the module.
pub fn create_docs_sample(
  file file: String,
  lines lines: #(Int, Int),
  path path: String,
) -> Sample {
  let assert Ok(text) = read("corpus/" <> file)
  let #(first, last) = lines
  let source =
    split(text, "\n")
    |> drop(first - 1)
    |> take(last - first + 1)
    |> join("\n")
  create_sample(path:, source: source <> "\n")
}
