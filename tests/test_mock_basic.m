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
asserts.istrue(exist('nelson.mock.TestCase', 'class') > 0);
asserts.istrue(ismethod('nelson.mock.TestCase', 'forInteractiveUse'));
%=============================================================================
tc = nelson.mock.TestCase.forInteractiveUse();
asserts.isequal(class(tc), 'nelson.mock.InteractiveTestCase');
[mock, behavior] = tc.createMock('AddedMethods', {'findUser', 'ping'}, ...
  'AddedProperties', {'Name', 'Balance'}, ...
  'AddedEvents', {'Changed'}, ...
  'DefaultPropertyValues', struct('Balance', 42));
%=============================================================================
asserts.istrue(ismethod(mock, 'findUser'));
asserts.istrue(ismethod(mock, 'ping'));
asserts.istrue(isprop(mock, 'Name'));
asserts.istrue(isprop(mock, 'Balance'));
asserts.istrue(any(strcmp(properties(mock), 'Name')));
asserts.istrue(any(strcmp(methods(behavior), 'findUser')));
asserts.istrue(any(strcmp(properties(behavior), 'Name')));
asserts.istrue(any(strcmp(events(mock), 'Changed')));
asserts.istrue(any(strcmp(events(behavior), 'Changed')));
%=============================================================================
tc.assignOutputsWhen(nelson.mock.withAnyInputs(behavior.findUser()), 'Unknown');
tc.assignOutputsWhen(behavior.findUser(1701), 'Jim');
asserts.isequal(mock.findUser(1), 'Unknown');
asserts.isequal(mock.findUser(1701), 'Jim');
asserts.isequal(mock.findUser(2), 'Unknown');
%=============================================================================
asserts.isequal(mock.Balance, 42);
mock.Name = 'Ada';
asserts.isequal(mock.Name, 'Ada');
%=============================================================================
