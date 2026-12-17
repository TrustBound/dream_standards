//// The rules on the examples of the text of the standards. Each rule finds
//// nothing in the correct examples, and finds each counterexample that it
//// claims.
////
//// Eight rules have no test on the correct examples. "About the examples"
//// at the top of the text says that the examples leave out function bodies
//// with `todo`, and leave out doc comments and their examples. So
//// `Lint.NoTodo` and the six `Docs` rules report the parts that the text
//// leaves out. The examples are also no package with tests, so
//// `Tests.TestFileForModule` reports each module of `src`.

import dream_quality/sample.{create_expected_problem, create_sample, run_rule}
import dream_standards.{
  few_paths, internal_folders, no_anonymous_logic, no_assert, no_compared_bool,
  no_copied_function, no_echo, no_empty_verbs, no_error_discard, no_fixed_option,
  no_fixed_text, no_global_state, no_hidden_imports_in_tests,
  no_hidden_unused_parameter, no_kept_capture, no_let_assert, no_lost_assertion,
  no_module_and_folder, no_module_prefix, no_needless_qualification,
  no_nested_case, no_paired_options, no_panic, no_property_without_get,
  no_short_words, one_matcher_per_file, order_in_file,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/standard_text.{
  Correct, Counterexample, create_section_sample, create_verdict_sample,
  get_blocks, is_counterexample,
}
import gleam/list.{count, length}
import matchers/have_problems.{have_problems}

pub fn tests() {
  describe("the rules on the examples of the standards", [
    it("reads each Gleam block of the text", fn() {
      // Arrange
      let text_blocks = 73

      // Act
      let blocks = get_blocks()

      // Assert
      length(blocks)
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
      count(blocks, is_counterexample)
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
    it("finds no call that keeps global state in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_global_state())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no copied function in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_copied_function())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no pair of options set together in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_paired_options())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no logic in an anonymous function in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_anonymous_logic())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no kept capture in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_kept_capture())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no function with too many paths in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, few_paths())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no hidden unused parameter in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_hidden_unused_parameter())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no panic in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_panic())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no let assert in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_let_assert())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no assert in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_assert())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no echo in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_echo())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no property without get_ in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_property_without_get())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no short word in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_short_words())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no verb that says nothing in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_empty_verbs())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no needless module name in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_needless_qualification())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no module that is also a folder in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_module_and_folder())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no module directly in internal in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, internal_folders())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no part out of order in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, order_in_file())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it(
      "finds no option that each call gives the same way in a correct example",
      fn() {
        // Arrange
        let sample = create_verdict_sample(Correct)

        // Act
        let run = run_rule(sample, no_fixed_option())

        // Assert
        run
        |> should
        |> have_problems([])
        |> or_fail_with("Expected no problem in a correct example")
      },
    ),
    it("finds no fixed text in place of a type in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_fixed_text())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no test that imports hidden code in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_hidden_imports_in_tests())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no lost assertion in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_lost_assertion())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no compared Bool in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected no problem in a correct example")
    }),
    it("finds no second matcher in a file in a correct example", fn() {
      // Arrange
      let sample = create_verdict_sample(Correct)

      // Act
      let run = run_rule(sample, one_matcher_per_file())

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
