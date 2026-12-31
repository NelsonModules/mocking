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
path_test = [modulepath('interpreter', 'tests'), '/classdef'];
addpath(path_test);
tc = nelson.mock.TestCase.forInteractiveUse();
[mock, behavior] = tc.createMock('ClassdefCounter', ...
  'MockedMethods', {'increment'}, ...
  'AddedMethods', {'extra'}, ...
  'AddedProperties', {'Tag'}, ...
  'ConstructorInputs', {0});
%=============================================================================
asserts.istrue(isa(mock, 'ClassdefCounter'));
asserts.istrue(ismethod(mock, 'increment'));
asserts.istrue(ismethod(mock, 'extra'));
asserts.istrue(isprop(mock, 'Tag'));
%=============================================================================
tc.assignOutputsWhen(nelson.mock.withExactInputs(behavior.extra()), 'ok');
asserts.isequal(mock.extra(), 'ok');
mock.increment(10);
tc.verifyCalled(behavior.increment(10));
%=============================================================================
asserts.checkerror('tc.createMock(''function_handle'')', ...
  sprintf(i18nHelpers('template', 'mocking:unsupportedSuperclass'), _('Superclass not found: function_handle')), ...
  'mocking:unsupportedSuperclass');
%=============================================================================
