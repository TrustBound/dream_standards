# Dependency test runs

Rangefinder tested `dream_standards` 1.0.1 at [`893586fc8f0a`](https://github.com/TrustBound/dream_standards/commit/893586fc8f0ac6cd9c8ab6e5bcb121a2fa471f5b) on 2026-12-22 with Gleam 1.19.2. Each successful trial ran `gleam test` with the pinned versions in its resolved manifest.

Rangefinder 0.1.0 ran 11 test commands. Of these, 8 passed with the requested versions. The table records the test runs in order. A version outside the original range can appear in an exploratory trial. A failure during a build can come from another dependency in the same installation.

The [generated report](COMPATIBILITY_REPORT.md) counts available versions in its summary. The rows below count the actual test commands and resolved versions.

## Direct dependencies by trial

Each row records all direct Hex versions selected by the resolver. Bold versions were pinned for that trial. The combined minimum uses all pins.

| Trial | Result | gleam_stdlib | dream_quality | dream_test | dream_snippets | simplifile |
|---:|---|---|---|---|---|---|
| 1 | Passed | 1.3.2 | **1.0.0** | 3.1.0 | 1.0.0 | 2.7.0 |
| 2 | Passed | **1.3.2** | 1.0.0 | 3.1.0 | 1.0.0 | 2.7.0 |
| 3 | Passed | **1.0.0** | 1.0.0 | 3.1.0 | 1.0.0 | 2.7.0 |
| 4 | Passed | 1.3.2 | 1.0.0 | 3.1.0 | **1.0.0** | 2.7.0 |
| 5 | Passed | 1.3.2 | 1.0.0 | **3.0.0** | 1.0.0 | 2.7.0 |
| 6 | Failed | 1.3.2 | 1.0.0 | **1.0.0** | 1.0.0 | 2.7.0 |
| 7 | Failed | 1.3.2 | 1.0.0 | **1.2.0** | 1.0.0 | 2.7.0 |
| 8 | Failed | 1.3.2 | 1.0.0 | **2.1.3** | 1.0.0 | 2.7.0 |
| 9 | Passed | 1.3.2 | 1.0.0 | **3.1.0** | 1.0.0 | 2.7.0 |
| 10 | Passed | 1.3.2 | 1.0.0 | 3.1.0 | 1.0.0 | **2.7.0** |
| 11 | Passed | **1.0.0** | **1.0.0** | **3.0.0** | **1.0.0** | **2.7.0** |

## Requests that did not reach the tests

These attempts give no test result for the requested version. A later successful test, if present, appears in the table above.

- dream_quality 1.0.0 — Hex rate limit
- dream_test 1.2.0 — Hex rate limit
- dream_test 2.1.0 — Dependency resolution failed
- dream_test 2.1.1 — Dependency resolution failed

## Reproduction

Run `dream_rangefinder` with its standard configuration and `--include-dev-deps` on a clean checkout of the measured commit. Use the pinned versions in the table to reproduce a particular test. The available versions on Hex can change.

[Compatibility overview](COMPATIBILITY.md) · [Constraint matrix](CONSTRAINT_ANALYSIS.md)
