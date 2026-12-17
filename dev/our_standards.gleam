//// The standards of this repository: every rule of the package, on its
//// own code. The folder `corpus` holds examples of the docs of Dream that
//// break rules on purpose, for the tests, so the run leaves it out.
////
//// Run it with `gleam run -m our_standards`.

import dream_quality/command.{run_command}
import dream_quality/standards.{add_package, create_standards, set_exclude}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_exclude(["corpus/**"])
  |> run_command
}
