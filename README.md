<!-- SPDX-License-Identifier: LGPL-3.0-or-later -->
# mocking for Nelson

A mock-object framework for [Nelson](https://nelson-lang.github.io/nelson-website/)
unit tests, exposed as the **`nelson.mock`** package.

`mocking` lets a test create a mock object with synthesized methods, properties
and events, stub what the mock returns (or throws) for given inputs, and then
verify how the mock was used. It is implemented entirely in `.m` and has no
dependency beyond Nelson, so it runs on every platform.

It is a macro (pure `.m`) external module: install it with the Nelson module
manager (`nmm`).

## Features

- **Create mocks**: `nelson.mock.TestCase` / `nelson.mock.InteractiveTestCase`
  with `createMock` (added methods, properties, default property values and
  events).
- **Stub behavior**: define what a call returns or does, optionally scoped to
  the arguments - actions `AssignOutputs`, `ReturnStoredValue`, `StoreValue`,
  `Invoke`, `DoNothing`, `ThrowException`; input matchers `withAnyInputs`,
  `withExactInputs`, `withNargout`; the `when` entry point.
- **Verify interactions**: constraints `WasCalled`, `WasSet`, `WasAccessed`,
  `Occurred`, and the recorded `InteractionHistory`.

## Requirements

- Nelson `>= 2.0.0`.
- No third-party dependency. All platforms.

## Install

With a package file:

```matlab
nmm('install', 'mocking-all-1.1.0.nmz');
nmm('load', 'mocking');
```

Or, for a local clone, load it directly:

```matlab
run([<path-to-mocking>, '/loader.m']);
```

## Usage

```matlab
tc = nelson.mock.TestCase.forInteractiveUse();

% A mock with synthesized methods, properties (with defaults) and events.
[mock, behavior] = tc.createMock('AddedMethods', {'findUser', 'ping'}, ...
  'AddedProperties', {'Name', 'Balance'}, ...
  'DefaultPropertyValues', struct('Balance', 42));

% Stub return values, optionally scoped to the arguments.
tc.assignOutputsWhen(nelson.mock.withAnyInputs(behavior.findUser()), 'Unknown');
tc.assignOutputsWhen(behavior.findUser(1701), 'Jim');

disp(mock.findUser(1701));   % 'Jim'
disp(mock.findUser(42));     % 'Unknown'
disp(mock.Balance);          % 42
```

## Tests

With the module loaded:

```matlab
test_run('mocking');
```

Each test also adds the package to the path on its own, so the suite can be run
directly from a checkout.

## License

`mocking` is released under the GNU Lesser General Public License v3.0 or later
(`LGPL-3.0-or-later`). See [LICENSE](LICENSE).
