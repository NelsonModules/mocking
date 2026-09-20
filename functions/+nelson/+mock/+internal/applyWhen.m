%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function applyWhen(behavior, action)
  if ~isa(action, 'nelson.mock.internal.Action')
    error('Nelson:mock:secondArgumentNotMockAction', 'Second argument must be a mock action.');
  end
  if isa(behavior, 'nelson.mock.MethodCallBehavior') && strcmp(behavior.Matcher, 'unspecified')
    error('Nelson:mock:ambiguousMethodCallSpecification', 'Ambiguous method call specification. Use withExactInputs or withAnyInputs.');
  end
  behavior.State.addRule(behavior, action);
end
%=============================================================================
