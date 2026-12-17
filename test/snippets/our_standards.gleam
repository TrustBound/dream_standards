import dream_quality/command.{run_command}
import dream_quality/standards.{add_package, create_standards}
import dream_standards.{create_dream_standards}

pub fn main() -> Nil {
  create_standards()
  |> add_package(create_dream_standards())
  |> run_command
}
