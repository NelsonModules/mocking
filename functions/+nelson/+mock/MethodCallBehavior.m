%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef MethodCallBehavior
  properties
    State
    Name
    Inputs = {}
    Matcher = 'unspecified'
    ExpectedNargout = []
    Kind = 'method'
  end

  methods
    function obj = MethodCallBehavior(state, name, inputs, matcher, expectedNargout)
      if nargin > 0
        obj.State = state;
        obj.Name = name;
        obj.Inputs = inputs;
        if numel(inputs) > 0
          obj.Matcher = 'exact';
        end
        obj.ExpectedNargout = expectedNargout;
      end
    end

    function behavior = withAnyInputs(behavior)
      behavior.Matcher = 'any';
      behavior.Inputs = {};
    end

    function behavior = withExactInputs(behavior)
      behavior.Matcher = 'exact';
    end

    function behavior = withNargout(n, behavior)
      if ~(isnumeric(n) && isscalar(n) && isreal(n) && isfinite(n) && n >= 0 && floor(n) == n)
        error('Nelson:mock:invalidNargout', 'Expected nargout must be a nonnegative finite integer scalar.');
      end
      behavior.ExpectedNargout = n;
    end

    function when(behavior, action)
      nelson.mock.internal.applyWhen(behavior, action);
    end
  end
end
