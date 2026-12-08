function run_all()
% RUN_ALL  Regenerate every result, table and figure of the ENM7005B
% truss coursework in one call. Runs in MATLAB R2021a+ and GNU Octave.
%
%   Stage 1  FEA model check
%   Stage 2  Design of experiments and regression models   (Task 1)
%   Stage 3  1D line search benchmark (own parabolic method) (Task 2)
%   Stage 4  Optimisation: surrogate, refinement, direct FEA (Task 2)
%   Stage 5  Figures
%   Stage 6  results/results_log.md
%
% Outputs go to results/. Built in toolbox solvers are skipped with a note
% when their toolbox is not installed.
% run_all is a function (call it as before: run_all) so its large
% intermediate results are not left in the workspace afterwards; RunMat
% packages the workspace with every run and refuses packages over 64 MB.

close all; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), 'src'));
root = setup_paths();
resultsDir = fullfile(root, 'results');
if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end
global num_called
num_called = 0;
tAll = tic;

[Truss, lim] = truss_config();

fprintf('\n===== Stage 1: FEA model check =====\n');
Truss.A = ones(1, 10);
[W, S, D] = fea_fixed(Truss, 0);
fprintf('  all A = 1: W = %.2f lb, max |stress| = %.1f psi, max |u| = %.4f in\n', W, S, D);

fprintf('\n===== Stage 2: DoE and regression =====\n');
M = stage_modelling(Truss, lim, resultsDir);

fprintf('\n===== Stage 3: 1D line search benchmark =====\n');
B = stage_1d(resultsDir);

fprintf('\n===== Stage 4: optimisation =====\n');
O = stage_optimisation(Truss, lim, M, resultsDir);

fprintf('\n===== Stage 5: figures =====\n');
figs = make_figures(Truss, lim, M, B, O, resultsDir);
fprintf('  %d figures written\n', size(figs, 1));

fprintf('\n===== Stage 6: results log =====\n');
runTime = toc(tAll);
write_results_log(root, Truss, lim, M, B, O, figs, runTime);
fprintf('  results/results_log.md written. Total time %.0f s\n', runTime);
end
