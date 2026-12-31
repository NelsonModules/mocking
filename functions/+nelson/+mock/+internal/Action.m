%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef Action < handle
  properties
    Kind = 'doNothing'
    Outputs = {}
    Identifier = 'mocking:action'
    Message = ''
    FunctionHandle = []
    RepeatCount = 1
    UsedCount = 0
    NextAction = []
  end

  methods
    function obj = Action(kind)
      if nargin > 0
        obj.Kind = kind;
      end
    end

    function action = select(obj)
      action = obj.peek();
      action.UsedCount = action.UsedCount + 1;
    end

    function action = peek(obj)
      action = obj;
      while ~isempty(action.NextAction) && ~isinf(action.RepeatCount) ...
          && action.UsedCount >= action.RepeatCount
        action = action.NextAction;
      end
    end

    function obj = repeat(obj, count)
      if ~(isnumeric(count) && isscalar(count) && isreal(count) ...
          && ((isfinite(count) && count > 0 && floor(count) == count) || count == Inf))
        error('mocking:invalidRepeatCount', 'Repeat count must be a positive numeric scalar or Inf.');
      end
      obj.RepeatCount = count;
    end

    function obj = then(obj, nextAction)
      if ~isa(nextAction, 'nelson.mock.internal.Action')
        error('mocking:invalidAction', 'Next action must be a mock action.');
      end
      obj.NextAction = nextAction;
    end

    function throw(obj)
      % A structure keeps the message verbatim (no format processing).
      error(struct('identifier', obj.Identifier, 'message', obj.Message));
    end
  end
end
