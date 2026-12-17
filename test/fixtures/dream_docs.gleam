//// Examples from the docs of the `dream` package, in the folder `corpus`,
//// as samples for the test kit of Dream Quality.

import dream_quality/sample.{type Sample, create_sample}
import gleam/list
import gleam/string
import simplifile

/// A sample with the lines `first` to `last` of a file of the corpus, at
/// `path`. The path gives the module name and the kind of the module.
pub fn create_docs_sample(
  file file: String,
  lines lines: #(Int, Int),
  path path: String,
) -> Sample {
  let assert Ok(text) = simplifile.read("corpus/" <> file)
  let #(first, last) = lines
  let source =
    string.split(text, "\n")
    |> list.drop(first - 1)
    |> list.take(last - first + 1)
    |> string.join("\n")
  create_sample(path:, source: source <> "\n")
}
