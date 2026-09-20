# Changelog

All notable changes to the `mocking` module are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
