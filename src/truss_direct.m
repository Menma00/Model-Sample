function [F, G, H] = truss_direct(A, Truss, lim)
% TRUSS_DIRECT  Truss sizing problem in lecture format, evaluated directly
% with the finite element model (no surrogate).
% Use it through a handle: fun = @(A) truss_direct(A, Truss, lim);
%
% Input  A : 1 x 10 bar areas (in^2)
% Outputs
%   F : objective, weight in units of 1000 lb (scaled so F is about 1-10)
%   G : 1 x 38 normalised constraints (see truss_constraints), G <= 0
%   H : 0 (no equality constraints)
%
% Penalty methods may try areas outside the bounds (even negative ones).
% The FEA is then run at the nearest in-bound design so it stays finite,
% while the bound constraints in G penalise the move.
% lecture/simplex.m passes each vertex with its objective value appended
% as an extra last entry, so keep only the 10 areas
A = A(1:10);
Aeval = min(max(A, lim.Amin), lim.Amax);
Truss.A = Aeval;
[W, stress, u] = fea_full(Truss);
F = truss_weight(A, Truss) / 1000;
G = truss_constraints(A, stress, u(1:8)', lim);
H = 0;
end
