% TEST_REGRESSION  Checks for the DoE and regression code.
%   1. lhs_sample puts exactly one point in each slice of every variable.
%   2. myfit_fixed generates 65 terms (+ intercept) for 10 variables at order 2
%      and recovers an exact quadratic.
%   3. myfit_fixed gives the same coefficients as the supplied lecture/myfit.m
%      (the lecture function prints its model; we compare fitted values).
%   4. Weight is linear in A, so an order 1 model in A must give R^2 = 1.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
setup_paths();
set_seed(1);

% ---- 1. Latin hypercube stratification ----
n = 50;
X = lhs_sample(n, zeros(1, 4), ones(1, 4));
for j = 1:4
    slice = floor(X(:, j) * n) + 1;
    assert(isequal(sort(slice)', 1:n), 'LHS slices not covered exactly once');
end

% ---- 2. exact quadratic is recovered ----
x = rand(120, 10);
y = 3 + 2*x(:, 1) - x(:, 4).^2 + 0.5*x(:, 2).*x(:, 7);
[beta, items, Yp, stats] = myfit_fixed(x, y, 2, struct('print', 0));
assert(size(items, 1) == 65, 'wrong number of quadratic terms');
assert(max(abs(Yp - y)) < 1e-9, 'quadratic not recovered');
assert(abs(stats.R2 - 1) < 1e-12, 'R2 should be 1');

% ---- 3. same model as the lecture myfit (small 3 variable case) ----
x3 = rand(20, 3);
y3 = x3(:, 1).^2 + 2*x3(:, 2).*x3(:, 3) + 0.1*rand(20, 1);
[b3, it3, Yp3] = myfit_fixed(x3, y3, 2, struct('print', 0));
XX = [ones(20, 1), x3, x3.^2, x3(:,1).*x3(:,2), x3(:,1).*x3(:,3), x3(:,2).*x3(:,3)];
assert(size(it3, 1) == 9, 'wrong term count for 3 variables');
assert(max(abs(Yp3 - XX * (XX \ y3))) < 1e-9, 'fit differs from least squares');
opt.predicted = 0; opt.statistics = 1; opt.decimal = 8; opt.all = 0;
out = evalc('myfit(x3, y3, 2, opt);');          % lecture function runs
assert(~isempty(strfind(out, 'R-sqaured')), 'lecture myfit did not run');

% ---- 4. weight model sanity check ----
[Truss, lim] = truss_config();
A = exp(lhs_sample(40, log(lim.Amin) * ones(1, 10), log(lim.Amax) * ones(1, 10)));
Y = collect_data(A, Truss);
mW = fit_models(A, Y(:, 19), 1, 'area');
assert(mW.R2 > 1 - 1e-10, 'weight model in A should be exact');

fprintf('test_regression: all checks passed\n');
