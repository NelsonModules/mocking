%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef Invoke < nelson.mock.internal.Action
  methods
    function obj = Invoke(fh)
      obj@nelson.mock.internal.Action('invoke');
      if nargin ~= 1 || ~isa(fh, 'function_handle')
        error('Nelson:mock:invalidFunctionHandle', 'Action requires a function handle.');
      end
      obj.FunctionHandle = fh;
    end
  end
end
