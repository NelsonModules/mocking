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
[mock, behavior] = tc.createMock('AddedMethods', {'ping'}, 'AddedProperties', {'Value'}, 'Strict', true);
%=============================================================================
asserts.checkerror('mock.ping()', sprintf(_('Unexpected method call: %s.'), 'ping'), 'mocking:unexpectedInteraction');
asserts.checkerror('mock.Value', sprintf(_('Unexpected property get: %s.'), 'Value'), 'mocking:unexpectedInteraction');
asserts.checkerror('mock.Value = 1', sprintf(_('Unexpected property set: %s.'), 'Value'), 'mocking:unexpectedInteraction');
%=============================================================================
tc.assignOutputsWhen(nelson.mock.withExactInputs(behavior.ping()), 12);
asserts.isequal(mock.ping(), 12);
tc.storeValueWhen(set(behavior.Value));
tc.returnStoredValueWhen(get(behavior.Value));
mock.Value = 9;
asserts.isequal(mock.Value, 9);
%=============================================================================
