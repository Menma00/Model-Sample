function X = lhs_sample(n, lo, hi)
% LHS_SAMPLE  Latin hypercube sample of n points in the box [lo, hi].
%
% Each variable's range is cut into n equal slices ("strata"). Every
% slice is used exactly once per variable, and the slices are matched up
% between variables at random. This spreads the points evenly along every
% axis with far fewer runs than a full factorial grid.
%
% Inputs
%   n  : number of points
%   lo : 1 x d lower corner of the box
%   hi : 1 x d upper corner of the box
% Output
%   X  : n x d matrix, one sample point per row
%
% Seed the random generator (set_seed) before calling for repeatable runs.

d = numel(lo);
X = zeros(n, d);
for j = 1:d
    order = randperm(n);              % random slice number for each point
    jitter = rand(1, n);              % random position inside the slice
    u = (order - 1 + jitter) / n;     % value in [0, 1], one per slice
    X(:, j) = lo(j) + u' * (hi(j) - lo(j));
end
end
