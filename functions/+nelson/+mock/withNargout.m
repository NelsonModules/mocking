%=============================================================================
% Copyright (c) 2016-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the mocking module for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function behavior = withNargout(n, behavior)
  if ~(isnumeric(n) && isscalar(n) && isreal(n) && isfinite(n) && n >= 0 && floor(n) == n)
    error('Nelson:mock:invalidNargout', 'Expected nargout must be a nonnegative finite integer scalar.');
  end
  behavior.ExpectedNargout = n;
end
%=============================================================================
