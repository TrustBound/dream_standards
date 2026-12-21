//// Check both public matcher vocabularies. Each sample is source for a
//// rule, so the project needs only one installed generation of Dream Test.

import dream_quality/sample.{create_expected_problem, create_sample, run_rule}
import dream_standards.{no_compared_bool, no_lost_assertion}
import dream_test/matchers.{or_fail_with, should}
import dream_test/unit.{describe, it}
import matchers/have_problems.{have_problems}

pub fn tests() {
  describe("assertions in Dream Test 3 and 4", [
    it("reports a discarded or_fail_with assertion", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_true, or_fail_with, should}\npub fn check(flag: Bool) {\n  flag |> should |> be_true |> or_fail_with(\"cart is empty\")\n  Ok(Nil)\n}\n",
        )

      // Act
      let run = run_rule(sample, no_lost_assertion())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "flag |> should |> be_true |> or_fail_with(\"cart is empty\")",
          message: "the result of this assertion is thrown away, so it can never fail the test: make it the last line of the test, and move the other check into a test of its own",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a returned or_fail_with assertion", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_true, or_fail_with, should}\npub fn check(flag: Bool) {\n  flag |> should |> be_true |> or_fail_with(\"cart is empty\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_lost_assertion())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("reports a comparison passed to be_true", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_true, or_fail_with, should}\npub fn check(count: Int) {\n  { count == 2 } |> should |> be_true |> or_fail_with(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "{ count == 2 } |> should |> be_true |> or_fail_with(\"check the cart\")",
          message: "be_true gets a comparison, so a failure shows only True or False: give the values to a matcher that compares them, and that shows both",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a Boolean value passed to be_true", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_true, or_fail_with, should}\npub fn check(flag: Bool) {\n  flag |> should |> be_true |> or_fail_with(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("reports a comparison passed to be_false", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_false, or_fail_with, should}\npub fn check(count: Int) {\n  { count == 2 } |> should |> be_false |> or_fail_with(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "{ count == 2 } |> should |> be_false |> or_fail_with(\"check the cart\")",
          message: "be_false gets a comparison, so a failure shows only True or False: give the values to a matcher that compares them, and that shows both",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a Boolean value passed to be_false", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{be_false, or_fail_with, should}\npub fn check(flag: Bool) {\n  flag |> should |> be_false |> or_fail_with(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("reports a discarded require_match assertion", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_true, require_match, should}\npub fn check(flag: Bool) {\n  flag |> should |> match_true |> require_match(\"cart is empty\")\n  Ok(Nil)\n}\n",
        )

      // Act
      let run = run_rule(sample, no_lost_assertion())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "flag |> should |> match_true |> require_match(\"cart is empty\")",
          message: "the result of this assertion is thrown away, so it can never fail the test: make it the last line of the test, and move the other check into a test of its own",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a returned require_match assertion", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_true, require_match, should}\npub fn check(flag: Bool) {\n  flag |> should |> match_true |> require_match(\"cart is empty\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_lost_assertion())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("reports a comparison passed to match_true", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_true, require_match, should}\npub fn check(count: Int) {\n  { count == 2 } |> should |> match_true |> require_match(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "{ count == 2 } |> should |> match_true |> require_match(\"check the cart\")",
          message: "match_true gets a comparison, so a failure shows only True or False: give the values to a matcher that compares them, and that shows both",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a Boolean value passed to match_true", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_true, require_match, should}\npub fn check(flag: Bool) {\n  flag |> should |> match_true |> require_match(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("reports a comparison passed to match_false", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_false, require_match, should}\npub fn check(count: Int) {\n  { count == 2 } |> should |> match_false |> require_match(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: "{ count == 2 } |> should |> match_false |> require_match(\"check the cart\")",
          message: "match_false gets a comparison, so a failure shows only True or False: give the values to a matcher that compares them, and that shows both",
        ),
      ])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
    it("accepts a Boolean value passed to match_false", fn() {
      // Arrange
      let sample =
        create_sample(
          path: "test/cart_test.gleam",
          source: "import dream_test/matchers.{match_false, require_match, should}\npub fn check(flag: Bool) {\n  flag |> should |> match_false |> require_match(\"check the cart\")\n}\n",
        )

      // Act
      let run = run_rule(sample, no_compared_bool())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the diagnostic list for this assertion")
    }),
  ])
}
