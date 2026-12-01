function x = area_to_x(A, transform)
% AREA_TO_X  Convert bar areas to the regression input variables.
%   'recip' : x = 1./A  (stress is force/area, so it is close to linear in 1/A)
%   'area'  : x = A
if strcmp(transform, 'recip')
    x = 1 ./ A;
else
    x = A;
end
end
