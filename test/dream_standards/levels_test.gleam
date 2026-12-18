//// The two rules of 12.6 on each row of its tables, and on the
//// counterexamples that the rule states in its text.

import dream_quality/sample.{create_expected_problem, run_rule}
import dream_standards.{dependency_levels, forbidden_development_dependencies}
import dream_test/matchers.{or_fail_with, should}
import dream_test/unit.{describe, it}
import fixtures/package_toml.{
  create_toml_sample, create_underscore_toml_sample, format_requirement,
}
import matchers/have_problems.{have_problems}

pub fn tests() {
  describe("the rules of 12.6 on the tables of the text", [
    it("accepts Dream on Dream HTTP Server", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream",
          dependencies: ["dream_http_server", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Mock Server on Dream HTTP Server", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_mock_server",
          dependencies: ["dream_http_server", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Model on Dream Postgres", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_model",
          dependencies: ["dream_postgres", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Migrate on Dream Postgres", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_migrate",
          dependencies: ["dream_postgres", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream HTTP Server on Dream Socket Server", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_http_server",
          dependencies: ["dream_socket_server", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream OpenSearch on Dream HTTP Client", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_opensearch",
          dependencies: ["dream_http_client", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Postgres on Dream UUID", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_postgres",
          dependencies: ["dream_uuid", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Standards on Dream Quality", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_standards",
          dependencies: ["dream_quality", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Quality Matchers on Dream Quality and Dream Test", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_quality_matchers",
          dependencies: ["dream_quality", "dream_test", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Quality on Dream Errors alone", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_quality",
          dependencies: ["dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Config on Dream Errors alone", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_config",
          dependencies: ["dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Errors with no Dream package", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_errors",
          dependencies: [],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("gives no level to the tools that a package uses for its tests", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_postgres",
          dependencies: ["dream_uuid", "dream_errors"],
          development: [
            "dream_test",
            "dream_snippets",
            "dream_quality",
            "dream_standards",
          ],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the development dependencies to have no level")
    }),
    it("accepts a package that is not in the table", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "shop",
          dependencies: ["dream", "dream_postgres"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected an app to pass")
    }),
    it("reports a package that ships with one at a higher level", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_uuid",
          dependencies: ["dream_postgres", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_postgres"),
          message: "dream_uuid is at level 1 and depends on dream_postgres at level 2: a package depends only on packages at a lower level",
        ),
      ])
      |> or_fail_with("Expected Dream Postgres to be too high for Dream UUID")
    }),
    it("reports a package that ships with one at its own level", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_test",
          dependencies: ["dream_snippets", "dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_snippets"),
          message: "dream_test is at level 1 and depends on dream_snippets at level 1: a package depends only on packages at a lower level",
        ),
      ])
      |> or_fail_with(
        "Expected Dream Snippets to be at the same level as Dream Test",
      )
    }),
    it("reports Dream Quality that ships with Dream Snippets", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_quality",
          dependencies: ["dream_errors", "dream_snippets"],
          development: ["dream_test"],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_snippets"),
          message: "dream_quality is at level 1 and depends on dream_snippets at level 1: a package depends only on packages at a lower level",
        ),
      ])
      |> or_fail_with(
        "Expected the tool to ship with Dream Errors alone, and Dream Snippets only for its tests",
      )
    }),
    it("reports Dream Errors that ships with a Dream package", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_errors",
          dependencies: ["dream_json"],
          development: [],
        )

      // Act
      let run = run_rule(sample, dependency_levels())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_json"),
          message: "dream_errors is at level 0 and depends on dream_json at level 1: a package depends only on packages at a lower level",
        ),
      ])
      |> or_fail_with("Expected Dream Errors to ship with no Dream package")
    }),
    it("accepts Dream Errors with plain Gleam tests", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_errors",
          dependencies: [],
          development: [],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Test that tests itself", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_test",
          dependencies: ["dream_errors"],
          development: [],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it("accepts Dream Snippets that tests itself with Dream Test", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_snippets",
          dependencies: ["dream_errors"],
          development: ["dream_test"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([])
      |> or_fail_with("Expected the row of the table to pass")
    }),
    it(
      "accepts Dream Quality that tests itself with Dream Test and Dream Snippets",
      fn() {
        // Arrange
        let sample =
          create_toml_sample(
            name: "dream_quality",
            dependencies: ["dream_errors"],
            development: ["dream_test", "dream_snippets"],
          )

        // Act
        let run = run_rule(sample, forbidden_development_dependencies())

        // Assert
        run
        |> should
        |> have_problems([])
        |> or_fail_with("Expected the row of the table to pass")
      },
    ),
    it(
      "accepts Dream Quality Matchers that tests itself with Dream Test and Dream Snippets",
      fn() {
        // Arrange
        let sample =
          create_toml_sample(
            name: "dream_quality_matchers",
            dependencies: ["dream_errors"],
            development: ["dream_test", "dream_snippets"],
          )

        // Act
        let run = run_rule(sample, forbidden_development_dependencies())

        // Assert
        run
        |> should
        |> have_problems([])
        |> or_fail_with("Expected the row of the table to pass")
      },
    ),
    it(
      "accepts every tool as a development dependency of another package",
      fn() {
        // Arrange
        let sample =
          create_toml_sample(
            name: "dream_postgres",
            dependencies: ["dream_errors"],
            development: [
              "dream_test",
              "dream_snippets",
              "dream_quality",
              "dream_standards",
            ],
          )

        // Act
        let run = run_rule(sample, forbidden_development_dependencies())

        // Assert
        run
        |> should
        |> have_problems([])
        |> or_fail_with("Expected the row of the table to pass")
      },
    ),
    it("reports Dream Test in the tests of Dream Errors", fn() {
      // Arrange
      let sample =
        create_toml_sample(name: "dream_errors", dependencies: [], development: [
          "dream_test",
        ])

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_test"),
          message: "dream_test must not be a development dependency of dream_errors: remove it, and check dream_errors with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports Dream Quality in the checks of Dream Test", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_test",
          dependencies: ["dream_errors"],
          development: ["dream_quality"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_quality"),
          message: "dream_quality must not be a development dependency of dream_test: remove it, and check dream_test with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports Dream Snippets in the checks of Dream Test", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_test",
          dependencies: ["dream_errors"],
          development: ["dream_snippets"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_snippets"),
          message: "dream_snippets must not be a development dependency of dream_test: remove it, and check dream_test with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports Dream Standards in the checks of Dream Snippets", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_snippets",
          dependencies: ["dream_errors"],
          development: ["dream_standards"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_standards"),
          message: "dream_standards must not be a development dependency of dream_snippets: remove it, and check dream_snippets with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports Dream Standards in the checks of Dream Quality", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_quality",
          dependencies: ["dream_errors"],
          development: ["dream_standards"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_standards"),
          message: "dream_standards must not be a development dependency of dream_quality: remove it, and check dream_quality with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports Dream Standards in the checks of Dream Quality Matchers", fn() {
      // Arrange
      let sample =
        create_toml_sample(
          name: "dream_quality_matchers",
          dependencies: ["dream_errors"],
          development: ["dream_standards"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_standards"),
          message: "dream_standards must not be a development dependency of dream_quality_matchers: remove it, and check dream_quality_matchers with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected the tool to be reported")
    }),
    it("reports a tool under the other name of the table", fn() {
      // Arrange
      let sample =
        create_underscore_toml_sample(
          name: "dream_test",
          dependencies: ["dream_errors"],
          development: ["dream_quality"],
        )

      // Act
      let run = run_rule(sample, forbidden_development_dependencies())

      // Assert
      run
      |> should
      |> have_problems([
        create_expected_problem(
          at: format_requirement("dream_quality"),
          message: "dream_quality must not be a development dependency of dream_test: remove it, and check dream_test with it from a project of its own",
        ),
      ])
      |> or_fail_with("Expected dev_dependencies to be read too")
    }),
  ])
}
