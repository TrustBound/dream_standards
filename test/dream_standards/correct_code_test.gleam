//// The rules of the package on code that the examples of the text do not
//// show: correct code that a rule must leave alone, and the breaks next to
//// it.

import dream_quality.{get_name, get_package_rules}
import dream_quality/sample.{create_expected_problem, create_sample, run_rule}
import dream_standards.{banned_first_words, create_dream_standards, listed_verb}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{filter, map}
import gleam/string.{contains}
import matchers/have_problems.{have_problems}

pub fn tests() -> TestSuite {
  describe("the rules on correct code", [
    it("reports a function that starts with no verb of the table", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/order.gleam",
          source: "pub fn process_order(total: Int) -> Int {\n  total\n}\n",
        )

      // Act
      let run = run_rule(sample, listed_verb())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "pub fn process_order",
          message: "process_order has no verb of your table, and does not end with the last word of its type Int: start the name with the verb of its job, or end it with that word",
        ),
      ])
      |> or_fail_with("Expected process_ to be no verb of the table")
    }),
    it(
      "takes print_, sort_, deserialize_, save_ and a conversion as verbs",
      fn() {
        // Arrange
        let sample =
          create_sample(
            path: "src/shop/order.gleam",
            source: "pub fn print_total(total: Int) -> Int {\n  total\n}\n\npub fn sort_totals(totals: List(Int)) -> List(Int) {\n  totals\n}\n\npub fn deserialize_total(text: String) -> String {\n  text\n}\n\npub fn save_total(total: Int) -> Int {\n  total\n}\n\npub fn status_to_code(status: Int) -> Int {\n  status\n}\n",
          )

        // Act
        let run = run_rule(sample, listed_verb())

        // Assert
        run
        |> should
        |> have_problems([])
        |> or_fail_with("Expected each verb of the table to be listed")
      },
    ),
    it("accepts a function that gives the tests about processes", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/shop/catalog_test.gleam",
          source: "fn process_tests() -> List(Int) {\n  [1, 2]\n}\n",
        )

      // Act
      let run = run_rule(sample, banned_first_words())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected process as a noun to pass")
    }),
    it("accepts a conversion from a process", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/worker.gleam",
          source: "pub fn process_to_text(process: Process) -> String {\n  process.name\n}\n",
        )

      // Act
      let run = run_rule(sample, banned_first_words())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected a conversion from a process to pass")
    }),
    it("reports a function that starts with do", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/mail.gleam",
          source: "fn do_send(text: String) -> Nil {\n  Nil\n}\n",
        )

      // Act
      let run = run_rule(sample, banned_first_words())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "fn do_send",
          message: "do_send starts with do, which your standards ban as a first word: start it with a verb that names the job",
        ),
      ])
      |> or_fail_with("Expected do to be reported")
    }),
    it("reports a function that starts with manage", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/pool.gleam",
          source: "fn manage_pool(size: Int) -> Int {\n  size\n}\n",
        )

      // Act
      let run = run_rule(sample, banned_first_words())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "fn manage_pool",
          message: "manage_pool starts with manage, which your standards ban as a first word: start it with a verb that names the job",
        ),
      ])
      |> or_fail_with("Expected manage to be reported")
    }),
    it("leaves copied functions to a person", fn() {
      // Arrange
      let package = create_dream_standards()

      // Act
      let copied_rules =
        filter(map(get_package_rules(package), get_name), contains(
          _,
          "NoCopiedFunction",
        ))

      // Assert
      copied_rules
      |> should
      |> be_equal([])
      |> or_fail_with("Expected no rule of copied functions in the package")
    }),
  ])
}
