%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef Occurred
  properties
    RespectingOrder = true
  end

  methods
    function obj = Occurred(varargin)
      if mod(numel(varargin), 2) ~= 0
        error('Nelson:mock:invalidConstraint:constraintOptionsNameValuePairs', 'Constraint options must be name-value pairs.');
      end
      k = 1;
      while k <= numel(varargin)
        name = obj.optionName(varargin{k});
        if strcmpi(name, 'RespectingOrder')
          obj.RespectingOrder = obj.logicalScalar(varargin{k + 1});
          k = k + 2;
        else
          error('Nelson:mock:invalidConstraint', 'Unknown constraint option.');
        end
      end
    end
  end

  methods (Access = private)
    function name = optionName(obj, value)
      if ~(ischar(value) || (isstring(value) && isscalar(value)))
        error('Nelson:mock:invalidConstraint:constraintOptionNamesTextScalars', 'Constraint option names must be text scalars.');
      end
      name = char(value);
    end

    function value = logicalScalar(obj, input)
      if ~(islogical(input) && isscalar(input))
        error('Nelson:mock:invalidConstraint:respectingOrderALogicalScalar', 'RespectingOrder must be a logical scalar.');
      end
      value = input;
    end
  end
end
