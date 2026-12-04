function tf = is_octave()
% IS_OCTAVE  True when running under GNU Octave, false in MATLAB.
% The Octave-only name is built at run time and the check is wrapped in
% try/catch, so MATLAB-like runtimes that reject the name (or lack
% exist) still parse this file and simply get false.
persistent cached
if isempty(cached)
    cached = false;
    try
        cached = exist(['OCTAVE', '_VERSION'], 'builtin') ~= 0;
    catch
        cached = false;
    end
end
tf = cached;
end
