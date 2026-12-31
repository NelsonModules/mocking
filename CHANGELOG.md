# Changelog

All notable changes to the `mocking` module are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-31

Compatibility update for Nelson 2.0.0.

### Added

- English and French message catalogs (`locale/`), registered when the module is
  loaded: argument errors, unexpected interactions, verification failures and
  default action messages.
- GitHub Actions workflow running the tests on Ubuntu
  26.04 and publishing the `.nmz` package and its checksum as artifacts.

### Changed

- **Breaking:** error identifiers now use the `mocking:` prefix instead of
  `Nelson:mock:` (e.g. `mocking:qualificationFailed`). Code that catches the old
  identifiers must be updated.
- `mocking_version` reads the version from `module.json`.

### Fixed

- `throwExceptionWhen` keeps the exception message verbatim; `%` and `\` sequences
  are no longer interpreted as a format.
- The test suite passes when Nelson runs in French.
- Removed a help link from the `nelson.mock` page that could not be resolved.

## [1.0.0] - 2026-09-20

First release of `mocking` as a standalone external module for Nelson, split out
of the Nelson core tree and packaged for the module manager (`nmm`). Pure `.m`,
no dependency beyond Nelson, all platforms.

### Added

- The `nelson.mock` package: `TestCase` and `InteractiveTestCase` with
  `createMock` (synthesized methods, properties, default property values and
  events).
- Behavior stubbing: actions `AssignOutputs`, `ReturnStoredValue`, `StoreValue`,
  `Invoke`, `DoNothing`, `ThrowException`; input matchers `withAnyInputs`,
  `withExactInputs`, `withNargout`; the `when` entry point.
- Interaction verification: constraints `WasCalled`, `WasSet`, `WasAccessed`,
  `Occurred`, and the recorded `InteractionHistory`.
- English/French help and a test suite; each test adds the package to the path
  on its own, so it runs directly from a checkout.

### Notes

- Requires Nelson `>= 2.0.0`.
