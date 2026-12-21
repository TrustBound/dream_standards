//// The test entrypoint: every suite, the progress and BDD reporters, and
//// the coverage gate that fails the run below 100% line coverage of src.

import dream_standards/assertion_names_test
import dream_standards/correct_code_test
import dream_standards/dream_docs_test
import dream_standards/examples_test
import dream_standards/levels_test
import dream_standards/package_test
import dream_standards/snippets_test
import dream_test/coverage.{json_path, minimum_percent, show_missing}
import dream_test/reporters/bdd
import dream_test/reporters/progress
import dream_test/runner.{
  exit_on_failure, progress_reporter, results_reporters, run,
}

pub fn main() {
  runner.new([
    assertion_names_test.tests(),
    correct_code_test.tests(),
    dream_docs_test.tests(),
    examples_test.tests(),
    levels_test.tests(),
    package_test.tests(),
    snippets_test.tests(),
  ])
  |> progress_reporter(progress.new())
  |> results_reporters([bdd.new()])
  |> runner.coverage(
    coverage.new()
    |> show_missing()
    |> minimum_percent(100.0)
    |> json_path("build/coverage/coverage.json"),
  )
  |> exit_on_failure()
  |> run()
}
