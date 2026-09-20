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
end
%=============================================================================
tc = nelson.mock.TestCase.forInteractiveUse();
%=============================================================================
asserts.istrue(ismethod(tc, 'createMock'));
asserts.istrue(ismethod(tc, 'assignOutputsWhen'));
asserts.istrue(ismethod(tc, 'throwExceptionWhen'));
asserts.istrue(ismethod(tc, 'storeValueWhen'));
asserts.istrue(ismethod(tc, 'returnStoredValueWhen'));
asserts.istrue(ismethod(tc, 'getMockHistory'));
asserts.istrue(ismethod(tc, 'clearMockHistory'));
asserts.istrue(ismethod(tc, 'verifyCalled'));
asserts.istrue(ismethod(tc, 'assertCalled'));
asserts.istrue(ismethod(tc, 'assumeCalled'));
asserts.istrue(ismethod(tc, 'fatalAssertCalled'));
asserts.istrue(ismethod(tc, 'verifyNotCalled'));
asserts.istrue(ismethod(tc, 'verifySet'));
asserts.istrue(ismethod(tc, 'verifyNotSet'));
asserts.istrue(ismethod(tc, 'verifyAccessed'));
asserts.istrue(ismethod(tc, 'verifyNotAccessed'));
%=============================================================================
asserts.isequal(nargin('nelson.mock.withAnyInputs'), 1);
asserts.isequal(nargout('nelson.mock.withAnyInputs'), 1);
asserts.isequal(nargin('nelson.mock.withExactInputs'), 1);
asserts.isequal(nargout('nelson.mock.withExactInputs'), 1);
asserts.isequal(nargin('nelson.mock.withNargout'), 2);
asserts.isequal(nargout('nelson.mock.withNargout'), 1);
asserts.isequal(nargin('nelson.mock.when'), 2);
asserts.isequal(nargout('nelson.mock.when'), 0);
asserts.istrue(exist('nelson.mock.InteractiveTestCase', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.AssignOutputs', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.StoreValue', 'class') > 0);
asserts.istrue(exist('nelson.mock.actions.ReturnStoredValue', 'class') > 0);
action = nelson.mock.actions.AssignOutputs(1);
asserts.istrue(ismethod(action, 'repeat'));
asserts.istrue(ismethod(action, 'then'));
%=============================================================================
[mock, behavior] = tc.createMock('AddedMethods', {'value'});
tc.assignOutputsWhen(nelson.mock.withNargout(1, nelson.mock.withExactInputs(behavior.value())), 11);
asserts.isequal(mock.value(), 11);
tc.verifyNotCalled(nelson.mock.withExactInputs(behavior.value(5)));
%=============================================================================
