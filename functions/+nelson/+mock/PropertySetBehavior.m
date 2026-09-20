%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef PropertySetBehavior
  properties
    State
    Name
    Inputs = {}
    Matcher = 'any'
    ExpectedNargout = 0
    Kind = 'propertySet'
  end

  methods
    function obj = PropertySetBehavior(state, name, inputs, matcher, expectedNargout)
      if nargin > 0
        obj.State = state;
        obj.Name = name;
        obj.Inputs = inputs;
        obj.Matcher = matcher;
        obj.ExpectedNargout = expectedNargout;
      end
    end

    function when(behavior, action)
      nelson.mock.internal.applyWhen(behavior, action);
    end
  end
end
