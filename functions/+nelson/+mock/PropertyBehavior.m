%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef PropertyBehavior
  properties
    State
    Name
  end

  methods
    function obj = PropertyBehavior(state, name)
      if nargin > 0
        obj.State = state;
        obj.Name = name;
      end
    end

    function behavior = get(obj)
      behavior = nelson.mock.PropertyGetBehavior(obj.State, obj.Name);
    end

    function behavior = set(obj)
      behavior = nelson.mock.PropertySetBehavior(obj.State, obj.Name, {}, 'any', []);
    end
  end
end
