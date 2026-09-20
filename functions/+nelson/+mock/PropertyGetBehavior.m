%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef PropertyGetBehavior
  properties
    State
    Name
    Inputs = {}
    Matcher = 'any'
    ExpectedNargout = 1
    Kind = 'propertyGet'
  end

  methods
    function obj = PropertyGetBehavior(state, name)
      if nargin > 0
        obj.State = state;
        obj.Name = name;
      end
    end
  end
end
