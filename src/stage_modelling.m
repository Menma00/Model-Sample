function M = stage_modelling(Truss, lim, resultsDir)
% STAGE_MODELLING  Task 1: design of experiments, FEA data collection and
% regression model comparison.
%
% Outputs (struct M)
%   At, Yt : 300 training designs and their FEA responses (collect_data)
%   Av, Yv : 100 independent validation designs and responses
%   nFullFactorial : runs a 5 level full factorial would need (5^10)
%   variants : 4 model types compared (1/A or A, order 2 or 1)
%   models   : fitted models, one per variant (stress and displacement)
%   R2, R2adj, R2val, RMSEval : 4 x 18 statistics (variant x output)
%   R2weight : R^2 of the order 1 weight model in A (sanity check, = 1)
% Writes doe_train.csv, doe_validation.csv, regression_comparison.csv.

nTrain = 300;
nVal = 100;
nVars = 10;
M.nFullFactorial = 5^nVars;   % lecture style grid with 5 levels per variable

% ---- Latin hypercube samples, uniform in log(A) ----
% Sampling log(A) uniformly puts as many points in [0.05, 0.5] as in
% [3.5, 35], so small areas (where stresses change fastest) are covered.
lo = log(lim.Amin) * ones(1, nVars);
hi = log(lim.Amax) * ones(1, nVars);
set_seed(0);
M.At = exp(lhs_sample(nTrain, lo, hi));
set_seed(1);                                  % different seed: independent set
M.Av = exp(lhs_sample(nVal, lo, hi));
M.Yt = collect_data(M.At, Truss);
M.Yv = collect_data(M.Av, Truss);

names = output_names();
header = [arrayfun(@(i) sprintf('A%d', i), 1:10, 'UniformOutput', false), names];
write_csv(fullfile(resultsDir, 'doe_train.csv'), header, [M.At, M.Yt]);
write_csv(fullfile(resultsDir, 'doe_validation.csv'), header, [M.Av, M.Yv]);

% ---- regression: 4 model types for the 18 stress/displacement outputs ----
M.variants = {'recip', 2; 'recip', 1; 'area', 2; 'area', 1};
M.variantNames = {'1/A, order 2', '1/A, order 1', 'A, order 2', 'A, order 1'};
nV = size(M.variants, 1);
M.R2 = zeros(nV, 18);
M.R2adj = zeros(nV, 18);
M.R2val = zeros(nV, 18);
M.RMSEval = zeros(nV, 18);
M.models = cell(1, nV);
for v = 1:nV
    model = fit_models(M.At, M.Yt(:, 1:18), M.variants{v, 2}, M.variants{v, 1});
    [r2v, rmse] = validate_model(model, M.Av, M.Yv(:, 1:18));
    M.models{v} = model;
    M.R2(v, :) = model.R2;
    M.R2adj(v, :) = model.R2adj;
    M.R2val(v, :) = r2v;
    M.RMSEval(v, :) = rmse;
    M.nTerms(v) = size(model.beta, 1);
    fprintf('  %-14s (%2d terms): mean training R2 %.3f, mean validation R2 %.3f\n', ...
            M.variantNames{v}, M.nTerms(v), mean(model.R2), mean(r2v));
end

% ---- weight: exactly linear in A, so an order 1 model in A must be exact ----
mW = fit_models(M.At, M.Yt(:, 19), 1, 'area');
M.R2weight = mW.R2;
fprintf('  weight model (A, order 1): R2 = %.12f\n', M.R2weight);

% ---- CSV: one row per output and model type ----
rows = zeros(nV * 18, 7);
k = 0;
for v = 1:nV
    for e = 1:18
        k = k + 1;
        rows(k, :) = [v, e, M.nTerms(v), M.R2(v, e), M.R2adj(v, e), M.R2val(v, e), M.RMSEval(v, e)];
    end
end
write_csv(fullfile(resultsDir, 'regression_comparison.csv'), ...
          {'variant', 'output', 'terms', 'R2_train', 'R2adj_train', 'R2_val', 'RMSE_val'}, rows);
end
