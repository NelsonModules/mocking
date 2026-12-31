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
[mock, behavior] = tc.createMock('AddedMethods', {'ping'}, 'AddedProperties', {'Value'});
%=============================================================================
mock.ping(1);
mock.ping(1);
mock.Value = 5;
value = mock.Value;
asserts.isequal(value, 5);
%=============================================================================
history = tc.getMockHistory(mock);
asserts.isequal(class(history), 'nelson.mock.InteractionHistory');
asserts.isequal(length(history), 4);
asserts.isequal(history(1).Type, 'method');
asserts.isequal(history(1).Name, 'ping');
%=============================================================================
tc.verifyCalled(behavior.ping(1), nelson.mock.constraints.WasCalled('WithCount', 2));
tc.assertCalled(behavior.ping(1));
tc.assumeCalled(behavior.ping(1));
tc.fatalAssertCalled(behavior.ping(1));
tc.verifyNotCalled(behavior.ping(2));
tc.assertNotCalled(behavior.ping(2));
tc.assumeNotCalled(behavior.ping(2));
tc.fatalAssertNotCalled(behavior.ping(2));
tc.verifyCalled({behavior.ping(1), set(behavior.Value), get(behavior.Value)}, ...
  nelson.mock.constraints.Occurred());
tc.verifyCalled({get(behavior.Value), behavior.ping(1)}, ...
  nelson.mock.constraints.Occurred('RespectingOrder', false));
tc.assertSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 5, 'WithCount', 1));
tc.assumeSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 5));
tc.fatalAssertSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 5));
tc.verifyNotSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 6));
tc.assertNotSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 6));
tc.assumeNotSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 6));
tc.fatalAssertNotSet(set(behavior.Value), nelson.mock.constraints.WasSet('ToValue', 6));
tc.assertAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 1));
tc.assumeAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 1));
tc.fatalAssertAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 1));
tc.verifyNotAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 2));
tc.assertNotAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 2));
tc.assumeNotAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 2));
tc.fatalAssertNotAccessed(get(behavior.Value), nelson.mock.constraints.WasAccessed('WithCount', 2));
asserts.checkerror('tc.verifyCalled(behavior.ping(2))', ...
  sprintf(_('Expected %s to be called. Observed count: %d.'), 'ping', 0), ...
  'mocking:qualificationFailed');
%=============================================================================
tc.clearMockHistory(mock);
asserts.isequal(length(tc.getMockHistory(mock)), 0);
%=============================================================================
