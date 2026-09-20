%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef AssignOutputs < nelson.mock.internal.Action
  methods
    function obj = AssignOutputs(varargin)
      obj@nelson.mock.internal.Action('assignOutputs');
      obj.Outputs = varargin;
    end
  end
end
