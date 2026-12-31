% SPDX-License-Identifier: LGPL-3.0-or-later
% CI entry point: builds dist/mocking-all-<version>.nmz and its .sha256 file.
% nmm('pack') validates, builds and tests the module without installing it.
root = fileparts(fileparts(nfilename('fullpath')));
status = true;
try
  dist = [root, '/dist'];
  if ~isdir(dist)
    mkdir(dist);
  end
  nmm('pack', root, dist);
catch ex
  disp(ex.message);
  status = false;
end
exit(double(~status));
