# Dependency compatibility

Rangefinder tested `dream_standards` 1.0.1 at [`893586fc8f0a`](https://github.com/TrustBound/dream_standards/commit/893586fc8f0ac6cd9c8ab6e5bcb121a2fa471f5b) on 2026-12-22 with Gleam 1.19.2. Each successful trial ran `gleam test` with the pinned versions in its resolved manifest.

The lowest and highest columns show the tested endpoints. All listed lowest versions passed together. A declared range also allows versions between or beyond those samples. The tests cover the package with its development dependencies.

| Package | Use | Requirement | Lowest passed | Highest passed |
|---|---|---|---|---|
| `dream_quality` | Runtime | `>= 1.0.0 and < 2.0.0` | 1.0.0 | 1.0.0 |
| `gleam_stdlib` | Runtime | `>= 1.0.0 and < 2.0.0` | 1.0.0 | 1.3.2 |
| `dream_snippets` | Development | `>= 1.0.0 and < 2.0.0` | 1.0.0 | 1.0.0 |
| `dream_test` | Development | `>= 3.0.0 and < 4.0.0` | 3.0.0 | 3.1.0 |
| `simplifile` | Development | `>= 2.7.0 and < 3.0.0` | 2.7.0 | 2.7.0 |

See the [individual test runs](COMPATIBILITY_REPORT.md) and the [constraints from other packages](CONSTRAINT_ANALYSIS.md).
