function O = stage_optimisation(Truss, lim, M, resultsDir)
% STAGE_OPTIMISATION  Task 2: solve the sizing problem in four settings and
% verify every answer with the FEA.
%   A. global surrogate (order 2 in 1/A, 300 points), lecture methods and
%      built in solvers, starting from all areas 10 and all areas 20
%   B. adaptive refinement of the surrogate around its optimum
%   C. final (refined) surrogate inside its trust region, all methods
%   D. directly on the FEA (the reference answer), all methods
%   E. sensitivity of the penalty answer to the constraint weight wg
% Output struct O holds every result; writes refinement_rounds.csv,
% penalty_sensitivity.csv and optimisation_comparison.csv.

% ---- settings shared by every lecture (penalty) method ----
opt.accuracy = 1e-3;   % stop when steps / brackets are smaller than this
opt.wf = 1;            % weight on the objective (W / 1000 lb)
opt.wg = 1000;         % weight on each normalised inequality constraint
opt.wh = 1;            % no equality constraints (H = 0)
opt.alpha = 1000;      % hj first step = alpha*accuracy = 1 in^2
O.opt = opt;

modelGlobal = M.models{1};                          % order 2 in 1/A
lb = lim.Amin * ones(1, 10);
ub = lim.Amax * ones(1, 10);
starts = [10 * ones(1, 10); 20 * ones(1, 10)];
startNames = {'all 10', 'all 20'};

% ---- A. global surrogate ----
fprintf('\n  A. global surrogate\n');
funG = @(A) truss_surrogate(A, modelGlobal, Truss, lim);
O.resG = run_lecture_methods(funG, starts, startNames, opt, Truss, lim, 'global surrogate');
O.resGB = run_builtin(funG, starts, startNames, lb, ub, Truss, lim, 'global surrogate', opt, 0);

% ---- B. adaptive refinement, started from the own method's answer ----
fprintf('\n  B. adaptive refinement\n');
iStart = find(strcmp({O.resG.method}, 'powell + parabolic (own)') & strcmp({O.resG.startLabel}, 'all 10'));
O.refineStart = O.resG(iStart).A;
set_seed(2);
maxRounds = 10;
% (outputs go to plain variables first: RunMat cannot yet assign several
% outputs straight into struct fields when inputs are struct fields too)
[rounds, modelFinal, boxLim, Aall, Yall] = adaptive_refine(O.refineStart, M.At, M.Yt, ...
    Truss, lim, opt, maxRounds, 150, 0.02);
O.rounds = rounds;
O.Aall = Aall;
O.Yall = Yall;
O.boxLim = boxLim;
O.modelFinal = modelFinal;
O.nFeaSurrogate = size(O.Aall, 1) + size(M.Av, 1);   % FEA runs behind the surrogate
rows = zeros(numel(O.rounds), 10);
for r = 1:numel(O.rounds)
    R = O.rounds(r);
    rows(r, :) = [r, R.nFit, R.Wsur, R.Wfea, R.stressRatio, R.dispRatio, R.maxViol, R.conError, R.nEdge, R.calls];
end
write_csv(fullfile(resultsDir, 'refinement_rounds.csv'), {'round', 'points_in_box', 'W_surrogate', ...
          'W_FEA', 'stress_ratio', 'disp_ratio', 'max_violation', 'constraint_error', 'bars_on_box_edge', 'calls'}, rows);

% ---- C. final surrogate inside its trust region ----
fprintf('\n  C. final (refined) surrogate\n');
funF = @(A) truss_surrogate(A, modelFinal, Truss, boxLim);
boxMid = 1 ./ ((1 ./ boxLim.Amin + 1 ./ boxLim.Amax) / 2);   % middle of the box in 1/A
startsF = [boxLim.Amax; boxMid];
startNamesF = {'box top', 'box mid'};
% (the trust region bounds are inside funF; answers are verified against
% the real limits lim)
O.resF = run_lecture_methods(funF, startsF, startNamesF, opt, Truss, lim, 'refined surrogate');
O.resFB = run_builtin(funF, startsF, startNamesF, boxLim.Amin, boxLim.Amax, Truss, lim, 'refined surrogate', opt, 1);

% ---- D. directly on the FEA ----
fprintf('\n  D. direct FEA\n');
funD = @(A) truss_direct(A, Truss, lim);
O.resD = run_lecture_methods(funD, starts(1, :), startNames(1), opt, Truss, lim, 'direct FEA');
O.resDB = run_builtin(funD, starts, startNames, lb, ub, Truss, lim, 'direct FEA', opt, 0);

% ---- E. penalty weight sensitivity (own method on the refined surrogate) ----
fprintf('\n  E. penalty weight sensitivity\n');
wgList = [100, 1000, 10000];
global num_called
O.sens = zeros(numel(wgList), 7);
for k = 1:numel(wgList)
    o = opt;
    o.wg = wgList(k);
    o.one = @parabolic;
    o.final = 0;
    o.max = 100;
    num_called = 0;
    [x, P] = powell(funF, boxMid, o);
    [F, G] = funF(x);
    v = verify_design(x, Truss, lim);
    O.sens(k, :) = [wgList(k), F * 1000, max(G(1:18)), v.W, v.stressRatio, v.dispRatio, num_called];
    fprintf('  wg = %6g: W_sur %.1f, predicted max g %.4f, W_FEA %.1f, stress %.4f, disp %.4f\n', ...
            wgList(k), F * 1000, max(G(1:18)), v.W, v.stressRatio, v.dispRatio);
end
write_csv(fullfile(resultsDir, 'penalty_sensitivity.csv'), {'wg', 'W_surrogate', 'max_g_predicted', ...
          'W_FEA', 'stress_ratio', 'disp_ratio', 'calls'}, O.sens);

% ---- reference: direct FEA optimum ----
% Lightest direct FEA answer that is strictly feasible (no limit exceeded by
% more than 0.01%). Penalty answers sit slightly outside the limits, so in
% practice this is the constrained solver (fmincon, or sqp under Octave).
% If none is strictly feasible, fall back to the 1% tolerance.
direct = [O.resDB, O.resD];
best = 0;
for tolRef = [1e-4, 0.01]
    for i = 1:numel(direct)
        ok = direct(i).verify.maxViol <= tolRef;
        if ok && (best == 0 || direct(i).verify.W < direct(best).verify.W - 1e-9)
            best = i;
        end
    end
    if best > 0
        break;
    end
end
O.ref = direct(best);
fprintf('\n  Reference (best feasible direct FEA) answer: %s, W = %.2f lb\n', O.ref.method, O.ref.verify.W);

% ---- one comparison table for every run ----
O.all = [O.resG, O.resGB, O.resF, O.resFB, O.resD, O.resDB];
rows = zeros(numel(O.all), 10);
for i = 1:numel(O.all)
    R = O.all(i);
    rows(i, :) = [i, R.Wpred, R.verify.W, R.verify.stressRatio, R.verify.dispRatio, ...
                  R.verify.feasible, R.calls, R.time, ...
                  100 * (R.verify.W - O.ref.verify.W) / O.ref.verify.W, norm(R.A - O.ref.A)];
end
write_csv(fullfile(resultsDir, 'optimisation_comparison.csv'), {'run', 'W_predicted', 'W_FEA', ...
          'stress_ratio', 'disp_ratio', 'feasible', 'calls', 'time_s', 'dW_percent', 'area_distance'}, rows);
areas = zeros(numel(O.all), 11);
for i = 1:numel(O.all)
    areas(i, :) = [i, O.all(i).A];
end
write_csv(fullfile(resultsDir, 'optimisation_areas.csv'), {'run', 'A1', 'A2', 'A3', 'A4', 'A5', ...
          'A6', 'A7', 'A8', 'A9', 'A10'}, areas);
fid = fopen(fullfile(resultsDir, 'optimisation_runs_key.csv'), 'w');
fprintf(fid, 'run,problem,method,start\n');
for i = 1:numel(O.all)
    fprintf(fid, '%d,%s,%s,%s\n', i, O.all(i).problem, O.all(i).method, O.all(i).startLabel);
end
fclose(fid);
end

