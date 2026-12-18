//// The standards of this repository: every rule of the package, on its
//// own code. Two places break rules on purpose, so the run leaves them
//// out: the folder `corpus`, with examples of the docs of Dream for the
//// tests, and `test/snippets/demo`, the code of the reports in the docs.
////
//// Each full run keeps the document of the rules in `STANDARDS.md`, and
//// the section for agents of the package in `AGENTS.md`. The baseline in
//// `standards_baseline` holds one problem: the Git dependency on Dream
//// Quality, which the release on Hex removes.
////
//// Run it with `gleam run -m our_standards`.

import dream_quality/command.{run_command_line}
import dream_quality/standards.{
  add_package, create_standards, set_agent_document, set_baseline, set_document,
  set_exclude,
}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_exclude(["corpus/**", "test/snippets/demo/**"])
  |> set_document("STANDARDS.md")
  |> set_baseline("standards_baseline")
  |> set_agent_document("AGENTS.md")
  |> run_command_line
}
