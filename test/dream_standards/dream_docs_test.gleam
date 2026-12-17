//// The rules on the examples of the docs of the `dream` package: the
//// naming conventions and the testing guide, in the folder `corpus`. Each
//// rule gives what the docs say about the example.
////
//// One example breaks the standard under which it sits: the permission
//// check drops an error reason, and the rule reports it.

import dream_quality/sample.{create_expected_problem, run_rule}
import dream_standards.{no_error_discard, no_module_prefix, no_nested_case}
import dream_test/matchers.{or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/dream_docs.{create_docs_sample}
import matchers/have_problems.{have_problems}

pub fn tests() {
  describe("the rules on the examples of the docs of Dream", [
    it("accepts the functions of the good namespace example", fn() {
      // Arrange
      let sample =
        create_docs_sample(
          file: "naming_module_namespace.gleam",
          lines: #(11, 18),
          path: "src/user.gleam",
        )

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with(
        "Expected show_user and app_router to pass in the module user",
      )
    }),
    it("reports the function of the user module that repeats its name", fn() {
      // Arrange
      let sample =
        create_docs_sample(
          file: "naming_user.gleam",
          lines: #(1, 20),
          path: "src/user.gleam",
        )

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "pub fn user_find",
          message: "the function name starts with the module name user: remove it, or name the module after its subject",
        ),
      ])
      |> or_fail_with("Expected user_find to be reported in the module user")
    }),
    it("reports the property name with no verb", fn() {
      // Arrange
      let sample =
        create_docs_sample(
          file: "naming_retrieval.gleam",
          lines: #(41, 44),
          path: "src/cookie.gleam",
        )

      // Act
      let run = run_rule(sample, no_module_prefix())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "pub fn cookie_name",
          message: "the function name starts with the module name cookie: remove it, or name the module after its subject",
        ),
      ])
      |> or_fail_with(
        "Expected cookie_name to be reported in the module cookie",
      )
    }),
    it("reports the reason that the permission check drops", fn() {
      // Arrange
      let sample =
        create_docs_sample(
          file: "naming_auth.gleam",
          lines: #(78, 90),
          path: "src/naming_auth.gleam",
        )

      // Act
      let run = run_rule(sample, no_error_discard())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "Error(_error) -> False",
          message: "This pattern drops the reason. Name it and use it. If there is no reason, write `Error(Nil)`.",
        ),
      ])
      |> or_fail_with("Expected the dropped reason of the permission check")
    }),
    it("reports the nested case of the testing guide and accepts its fix", fn() {
      // Arrange
      let sample =
        create_docs_sample(
          file: "contributing_testing_standards.gleam",
          lines: #(70, 97),
          path: "test/contributing_testing_standards_test.gleam",
        )

      // Act
      let run = run_rule(sample, no_nested_case())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "case response.body {",
          message: "case nested inside case, factor it into a helper",
        ),
      ])
      |> or_fail_with("Expected only the nested case of the bad example")
    }),
    it(
      "reports the dropped reason of the testing guide and accepts its fix",
      fn() {
        // Arrange
        let sample =
          create_docs_sample(
            file: "contributing_testing_standards.gleam",
            lines: #(99, 114),
            path: "test/contributing_testing_standards_test.gleam",
          )

        // Act
        let run = run_rule(sample, no_error_discard())

        // Assert
        run
        |> should
        |> have_problems([
          create_expected_problem(
            at: "Error(_) -> 0",
            message: "This pattern drops the reason. Name it and use it. If there is no reason, write `Error(Nil)`.",
          ),
        ])
        |> or_fail_with("Expected only the dropped reason of the bad example")
      },
    ),
  ])
}
