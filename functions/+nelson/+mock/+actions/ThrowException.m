%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef ThrowException < nelson.mock.internal.Action
  methods
    function obj = ThrowException(varargin)
      obj@nelson.mock.internal.Action('throwException');
      if nargin == 0
        obj.Identifier = 'Nelson:mock:thrownException';
        obj.Message = 'Mock action threw an exception.';
      elseif nargin == 1
        value = varargin{1};
        if ischar(value) || (isstring(value) && isscalar(value))
          obj.Identifier = 'Nelson:mock:thrownException';
          obj.Message = char(value);
        elseif isstruct(value) && isfield(value, 'identifier') && isfield(value, 'message')
          obj.Identifier = value.identifier;
          obj.Message = value.message;
        else
          error('Nelson:mock:invalidException', 'Exception must be a message or an exception structure.');
        end
      elseif nargin == 2
        obj.Identifier = char(varargin{1});
        obj.Message = char(varargin{2});
      else
        error('Nelson:mock:incorrectNumberOfInputs', 'Incorrect number of input arguments.');
      end
    end
  end
end
