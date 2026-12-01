function t = table(varargin)
% TABLE  Octave only shim for MATLAB's table. Only used by lecture/myfit.m
% to display predicted values: the columns are joined into one matrix.
t = [varargin{:}];
end
