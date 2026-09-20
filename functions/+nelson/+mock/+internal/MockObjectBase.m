%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef MockObjectBase < handle
  properties (Access = protected)
    MockState
  end

  methods
    function obj = MockObjectBase(varargin)
      if nargin > 0
        obj.MockState = varargin{1};
      end
    end

    function varargout = mockInvoke(obj, name, args, requestedNargout)
      if requestedNargout == 0
        obj.MockState.invokeNoOutputs(name, args);
      else
        [varargout{1:requestedNargout}] = obj.MockState.invoke(name, args, requestedNargout);
      end
    end

    function value = mockGet(obj, name)
      value = obj.MockState.getProperty(name);
    end

    function mockSet(obj, name, value)
      obj.MockState.setProperty(name, value);
    end

    function state = mockState(obj)
      state = obj.MockState;
    end
  end
end
