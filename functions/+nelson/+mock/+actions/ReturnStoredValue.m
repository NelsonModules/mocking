%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef ReturnStoredValue < nelson.mock.internal.Action
  methods
    function obj = ReturnStoredValue()
      obj@nelson.mock.internal.Action('returnStoredValue');
    end
  end
end
