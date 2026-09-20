%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef WasSet
  properties
    ToValue = []
    HasToValue = false
    WithCount = []
  end

  methods
    function obj = WasSet(varargin)
      obj = obj.parse(varargin{:});
    end

    function tf = accepts(obj, item)
      tf = true;
      if obj.HasToValue
        tf = ~isempty(item.Inputs) && isequaln(item.Inputs{1}, obj.ToValue);
      end
    end

    function tf = countAccepts(obj, count)
      tf = count > 0;
      if ~isempty(obj.WithCount)
        tf = count == obj.WithCount;
      end
    end
  end

  methods (Access = private)
    function obj = parse(obj, varargin)
      if mod(numel(varargin), 2) ~= 0
        error('Nelson:mock:invalidConstraint:constraintOptionsNameValuePairs', 'Constraint options must be name-value pairs.');
      end
      k = 1;
      while k <= numel(varargin)
        name = obj.optionName(varargin{k});
        if strcmpi(name, 'ToValue')
          obj.ToValue = varargin{k + 1};
          obj.HasToValue = true;
          k = k + 2;
        elseif strcmpi(name, 'WithCount')
          obj.WithCount = obj.countValue(varargin{k + 1});
          k = k + 2;
        else
          error('Nelson:mock:invalidConstraint', 'Unknown constraint option.');
        end
      end
    end

    function name = optionName(obj, value)
      if ~(ischar(value) || (isstring(value) && isscalar(value)))
        error('Nelson:mock:invalidConstraint:constraintOptionNamesTextScalars', 'Constraint option names must be text scalars.');
      end
      name = char(value);
    end

    function count = countValue(obj, value)
      if ~(isnumeric(value) && isscalar(value) && isreal(value) && isfinite(value) && value >= 0 ...
          && floor(value) == value)
        error('Nelson:mock:invalidConstraint:withCountANonnegativeFiniteIntegerScalar', 'WithCount must be a nonnegative finite integer scalar.');
      end
      count = value;
    end
  end
end
