%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef BehaviorObjectBase < handle
  properties (Access = protected)
    MockState
    BehaviorPackage = 'nelson.mock'
  end

  methods
    function obj = BehaviorObjectBase(varargin)
      if nargin > 0
        obj.MockState = varargin{1};
      end
      if nargin > 1
        obj.BehaviorPackage = varargin{2};
      end
    end

    function behavior = mockMethodBehavior(obj, name, args)
      behavior = feval([obj.BehaviorPackage, '.MethodCallBehavior'], obj.MockState, name, args, 'exact', []);
    end

    function behavior = mockPropertyBehavior(obj, name)
      behavior = feval([obj.BehaviorPackage, '.PropertyBehavior'], obj.MockState, name);
    end

    function state = mockState(obj)
      state = obj.MockState;
    end
  end
end
