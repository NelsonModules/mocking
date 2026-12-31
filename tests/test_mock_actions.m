%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
if exist('nelson.mock.TestCase', 'class') == 0
  addpath([fileparts(mfilename('fullpathext')), '/../functions']);
  i18nHelpers('register', 'mocking', [fileparts(mfilename('fullpathext')), '/..']);
end
%=============================================================================
tc = nelson.mock.TestCase.forInteractiveUse();
[mock, behavior] = tc.createMock('AddedMethods', {'nextValue', 'failNow', 'apply'}, ...
  'AddedProperties', {'Value'});
%=============================================================================
action = nelson.mock.actions.AssignOutputs(1);
action = action.repeat(2);
action = action.then(nelson.mock.actions.AssignOutputs(2));
nelson.mock.when(nelson.mock.withExactInputs(behavior.nextValue()), action);
asserts.isequal(mock.nextValue(), 1);
asserts.isequal(mock.nextValue(), 1);
asserts.isequal(mock.nextValue(), 2);
%=============================================================================
tc.throwExceptionWhen(nelson.mock.withExactInputs(behavior.failNow()), ...
  'mocking:testFailure', 'forced failure');
asserts.checkerror('mock.failNow()', 'forced failure', 'mocking:testFailure');
%=============================================================================
% the exception message is kept verbatim: no format or escape processing
message = 'custom 50% done \n C:\temp %s %d';
identifiers = {'mocking:testFailure', 'mocking:invalidMock', 'Nelson:UndefinedFunction', ''};
for k = 1:numel(identifiers)
  [other, otherBehavior] = tc.createMock('AddedMethods', {'failNow'});
  tc.throwExceptionWhen(nelson.mock.withExactInputs(otherBehavior.failNow()), ...
    identifiers{k}, message);
  try
    other.failNow();
    caught = [];
  catch caught
  end
  asserts.isfalse(isempty(caught));
  asserts.isequal(caught.identifier, identifiers{k});
  asserts.isequal(caught.message, message);
end
%=============================================================================
nelson.mock.when(behavior.apply(4), nelson.mock.actions.Invoke(@(x) x + 10));
asserts.isequal(mock.apply(4), 14);
%=============================================================================
nelson.mock.when(behavior.apply(5), nelson.mock.actions.DoNothing());
asserts.isequal(mock.apply(5), []);
%=============================================================================
tc.storeValueWhen(set(behavior.Value));
tc.returnStoredValueWhen(get(behavior.Value));
mock.Value = 33;
asserts.isequal(mock.Value, 33);
%=============================================================================
nelson.mock.when(behavior.apply(6), nelson.mock.actions.AssignOutputs(1));
try
  [a, b] = mock.apply(6);
  error('mocking:testFailure', _('Expected mock action to fail.'));
catch ME
  asserts.isequal(ME.identifier, 'Nelson:unassignedOutputs');
  asserts.isequal(ME.message, _('Mock action did not assign all requested output arguments.'));
end
%=============================================================================
