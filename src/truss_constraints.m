function G = truss_constraints(A, stress, u, lim)
% TRUSS_CONSTRAINTS  Normalised inequality constraints, feasible when G <= 0.
%   G(1:10)  |sigma_i| / sigma_allow - 1     stress in each bar
%   G(11:18) |u_j| / u_allow - 1             each free displacement
%   G(19:28) (Amin - A_i) / Amin             lower bound on each area
%   G(29:38) A_i / Amax - 1                  upper bound on each area
% Dividing by the limit makes every constraint dimensionless, so one
% penalty weight suits them all.
G = [abs(stress) / lim.sigma - 1, ...
     abs(u) / lim.disp - 1, ...
     (lim.Amin - A) ./ lim.Amin, ...
     A ./ lim.Amax - 1];
end
