//// The rules on the examples of the text of the standards. Each rule finds
//// nothing in the correct examples, and finds each counterexample that it
//// claims.

import dream_quality/sample.{create_expected_problem, create_sample, run_rule}
import dream_standards.{no_error_discard, no_module_prefix, no_nested_case}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/standard_text.{
  Correct, Counterexample, create_section_sample, create_verdict_sample,
  get_blocks, is_counterexample,
}
import gleam/list
import matchers/have_problems.{have_problems}

pub fn tests() {
  describe("the rules on the examples of the standards", [
    it("reads each Gleam block of the text", fn() {
      // Arrange
      let text_blocks = 73

      // Act
      let blocks = get_blocks()

      // Assert
      list.length(blocks)
      |> should
      |> be_equal(text_blocks)
      |> or_fail_with("Expected the 73 Gleam blocks of the text")
    }),
    it("reads the counterexamples of the text as counterexamples", fn() {
      // Arrange
      let text_counterexamples = 32

      // Act
      let blocks = get_blocks()

      // Assert
      list.count(blocks, is_counterexample)
      |> should
      |> be_equal(text_counterexamples)
      |> or_fail_with("Expected the 32 blocks after a line with ❌")
    }),
    it("finds no nested case in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_nested_case())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no dropped reason in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_error_discard())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no repeated module name in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("reports the nested case of the counterexample of 3.1", fn() {
      // Arrange
      let sample = create_section_sample("3.1", Counterexample)

      // Act
      let run = run_rule(sample, no_nested_case())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "case order.paid {",
          message: "case nested inside case, factor it into a helper",
        ),
      ])
      |> or_fail_with("Expected the inner case of 3.1")
    }),
    it("reports the dropped reason of the counterexample of 6.1", fn() {
      // Arrange
      let sample = create_section_sample("6.1", Counterexample)

      // Act
      let run = run_rule(sample, no_error_discard())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "Error(_) -> 3000",
          message: "This pattern drops the reason. Name it and use it. If there is no reason, write `Error(Nil)`.",
        ),
      ])
      |> or_fail_with("Expected the Error(_) of 6.1")
    }),
    it("reports each repeated module name of the counterexamples of 4.2", fn() {
      // Arrange
      let sample = create_section_sample("4.2", Counterexample)

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "pub fn router_add_route",
          message: "the function name starts with the module name router: remove it, or name the module after its subject",
        ),
        create_expected_problem(
          at: "pub fn cookie_name",
          message: "the function name starts with the module name cookie: remove it, or name the module after its subject",
        ),
        create_expected_problem(
          at: "pub fn cookie_value",
          message: "the function name starts with the module name cookie: remove it, or name the module after its subject",
        ),
      ])
      |> or_fail_with("Expected the three names of 4.2")
    }),
    it("accepts the clear conversion that 4.2 allows", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/vector.gleam",
          source: "pub fn vector_to_list(vector: Vector) -> List(Float)\n",
        )

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected vector_to_list in vector.gleam to pass")
    }),
    it("accepts a private function that repeats the module name", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "src/shop/router.gleam",
          source: "fn router_add_route(router: Router) -> Router {\n  router\n}\n",
        )

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected a private function to pass, as 4.2 says")
    }),
  ])
}
