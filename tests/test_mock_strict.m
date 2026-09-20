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
[mock, behavior] = tc.createMock('AddedMethods', {'ping'}, 'AddedProperties', {'Value'}, 'Strict', true);
%=============================================================================
asserts.checkerror('mock.ping()', 'Unexpected method call: ping.', 'Nelson:mock:unexpectedInteraction');
asserts.checkerror('mock.Value', 'Unexpected property get: Value.', 'Nelson:mock:unexpectedInteraction');
asserts.checkerror('mock.Value = 1', 'Unexpected property set: Value.', 'Nelson:mock:unexpectedInteraction');
%=============================================================================
tc.assignOutputsWhen(nelson.mock.withExactInputs(behavior.ping()), 12);
asserts.isequal(mock.ping(), 12);
tc.storeValueWhen(set(behavior.Value));
tc.returnStoredValueWhen(get(behavior.Value));
mock.Value = 9;
asserts.isequal(mock.Value, 9);
%=============================================================================
