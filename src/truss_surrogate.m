function [F, G, H] = truss_surrogate(A, model, Truss, lim)
% TRUSS_SURROGATE  Truss sizing problem in lecture format, using the
% regression models instead of the FEA.
% Use it through a handle: fun = @(A) truss_surrogate(A, model, Truss, lim);
%
% Inputs
%   A     : 1 x 10 bar areas (in^2)
%   model : fitted models from fit_models; outputs 1-10 are the bar
%           stresses, 11-18 the free displacements
%   lim   : limits; lim.Amin / lim.Amax are the bounds of the region where
%           the surrogate is trusted
% Outputs
%   F : weight / 1000 (exact, weight is linear in A)
%   G : 1 x 38 normalised constraints from predicted stress/displacement
%   H : 0
%
% The surrogate is only evaluated inside the bounds (the polynomial in 1/A
% is meaningless for A <= 0); bound violations are penalised through G.
% lecture/simplex.m passes each vertex with its objective value appended
% as an extra last entry, so keep only the 10 areas
A = A(1:10);
Aeval = min(max(A, lim.Amin), lim.Amax);
yhat = predict_model(model, Aeval);
F = truss_weight(A, Truss) / 1000;
G = truss_constraints(A, yhat(1:10), yhat(11:18), lim);
H = 0;
end
