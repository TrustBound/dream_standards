# Dream Standards 1.0.1 Release Notes

**Release Date:** not released yet

This patch keeps the two assertion checks active when a package migrates to Dream Test 4.

## Key Highlights

A test that discards an assertion can pass even when the values differ. The checker now catches that mistake with both generations of Dream Test.

## What's New

The rule names, severity and public functions stay the same. Projects using Dream Test 3 and 4 can use the same rule package.

## Bug Fixes

- `Tests.NoLostAssertion` recognizes `require_match` as well as `or_fail_with`.
- `Tests.NoComparedBool` recognizes `match_true` and `match_false` alongside `be_true` and `be_false`. Both generations use `should`.

## Testing

On macOS 27.2.1 arm64 with Gleam 1.19.2 and Erlang/OTP 29, all 116 tests passed with 320 of 320 executable lines covered. Of the 12 new cases, three failed before the fix. They cover a discarded assertion and comparisons given to both new Boolean matchers. The other cases protect the older names and valid assertions.

## Upgrading

### Migration Guide

After publication, update an exact `dream_standards` pin to `1.0.1` in the checker project. Run `gleam deps update dream_standards` and inspect `gleam run -m our_standards -- check --config --all`. If the checker is in `standards/`, run both commands there. Review the generated rules and checklist, then fix any newly reported tests.

A package that overrides one of these rules must update its list of names or use the rule provided here. A custom pass that was added only to recognize Dream Test 4 can be retired once the new settings are verified. The examples in the standards text still use the published Dream Test 3 API.

## Documentation

See [Check a package](../docs/guides/checking-a-package.md) for the settings and [A project of its own](../docs/guides/own-project.md) for standalone checkers.

## Community

Report missed assertions with a minimal code example and the checker configuration in [Dream Standards issues](https://github.com/TrustBound/dream_standards/issues).
