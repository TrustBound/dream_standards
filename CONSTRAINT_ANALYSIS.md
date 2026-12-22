# Constraint Matrix Analysis

[Compatibility overview](COMPATIBILITY.md) · [Test runs](COMPATIBILITY_REPORT.md)

## What Each Package Requires

This table shows the version constraints each package places on shared dependencies.

| Package (version)            | dream_quality | gleam_stdlib | dream_snippets | dream_test | simplifile |
|------------------------------|---------------|--------------|----------------|------------|------------|
| dream_quality (1.0.0)        | -             | >= 1.0.0     | -              | -          | >= 2.7.0   |
| gleam_stdlib (1.3.2)         | -             | -            | -              | -          | -          |
| dream_snippets (1.0.0) [dev] | -             | >= 1.0.0     | -              | -          | >= 2.4.0   |
| dream_test (3.0.0) [dev]     | -             | >= 0.60.0    | -              | -          | -          |
| simplifile (2.7.0) [dev]     | -             | >= 0.34.0    | -              | -          | -          |

## Bottleneck Analysis

Rangefinder attributed the highest lower bounds to the following packages. The table reflects the package versions shown in each row.

- **gleam_stdlib**: Minimum >= 1.0.0 (forced by: dream_quality, dream_snippets)
- **simplifile**: Minimum >= 2.7.0 (forced by: dream_quality)

## Interpretation

- If you want to support older versions of a dependency, you need to also
  support older versions of the packages that force it higher.
- Packages marked with `-` don't have a direct dependency on that column's package.
- Packages marked with `[dev]` are dev-dependencies.
