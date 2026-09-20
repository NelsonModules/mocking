%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef InteractionHistory
  properties
    Type = ''
    Name = ''
    Inputs = {}
    Nargout = 0
    Value = []
    Error = []
    Order = 0
  end

  methods
    function obj = InteractionHistory(record)
      if nargin > 0
        obj.Type = record.Type;
        obj.Name = record.Name;
        obj.Inputs = record.Inputs;
        obj.Nargout = record.Nargout;
        obj.Value = record.Value;
        obj.Error = record.Error;
        obj.Order = record.Order;
      end
    end
  end
end
