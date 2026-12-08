function results = run_builtin(fun, starts, startLabels, lb, ub, Truss, lim, label, penOption, useGA)
% RUN_BUILTIN  Solve the truss problem with built in MATLAB solvers.
%
%   fmincon (sqp and interior-point)  needs the Optimization Toolbox
%   ga                                needs the Global Optimization Toolbox
%                                     (only run when useGA = 1)
%   fminsearch                        base MATLAB, also in Octave; used on
%                                     the same penalty function as the
%                                     lecture methods for a like for like test
%   sqp                               Octave only. Run when fmincon is not
%                                     available and labelled as an Octave
%                                     substitute; it is NOT fmincon.
% Solvers that are not available are skipped with a printed note.
%
% Inputs
%   fun        : problem in lecture format [F,G,H] = fun(A); G(1:18) are the
%                stress and displacement constraints, G(19:38) the bounds
%   starts     : k x 10 starting points
%   startLabels: k names for the starting points (for the tables)
%   lb, ub     : 1 x 10 bounds passed to the constrained solvers
%   Truss, lim : for FEA verification of every answer
%   label      : problem description stored with the results
%   penOption  : struct with penalty weights wf, wg, wh (for fminsearch)
%   useGA      : 1 to run ga (surrogate only, it needs many evaluations)
% Output
%   results : struct array like run_lecture_methods (method, problem, start,
%             A, Wpred, calls, time, verify, hist, note)

isOctave = is_octave();
hasFmincon = ~isOctave && has_solver('fmincon', 'Optimization_Toolbox');
hasGA = ~isOctave && has_solver('ga', 'GADS_Toolbox');
hasSqp = isOctave && has_solver('sqp', '');

if ~hasFmincon
    fprintf('  NOTE: fmincon not available (needs MATLAB Optimization Toolbox): skipped.\n');
end
if useGA && ~hasGA
    fprintf('  NOTE: ga not available (needs MATLAB Global Optimization Toolbox): skipped.\n');
end

results = struct([]);
tracked = @(x) tracked_fun(x, fun);
objective = @(A) objective_only(A, tracked);
constraints = @(A) physical_constraints(A, tracked);
penalised = @(A) penalised_value(A, tracked, penOption);

for k = 1:size(starts, 1)
    x0 = starts(k, :);
    sl = startLabels{k};

    if hasFmincon
        algorithms = {'sqp', 'interior-point'};
        for a = 1:2
            opts = optimoptions('fmincon', 'Algorithm', algorithms{a}, 'Display', 'off', ...
                                'MaxFunctionEvaluations', 20000, 'MaxIterations', 2000);
            track_start(10, penOption);
            tic;
            [x, fval, flag] = fmincon(objective, x0, [], [], [], [], lb, ub, constraints, opts);
            results = add_result(results, ['fmincon ' algorithms{a}], label, x0, sl, x, ...
                                 toc, track_stop(), fun, Truss, lim, sprintf('exitflag %d', flag));
        end
    end

    if hasSqp
        % Octave sqp: minimise f(x) subject to h(x) >= 0 and lb <= x <= ub,
        % with column vectors, so the constraints are -G and x is transposed.
        f = @(x) objective(x');
        h = @(x) -constraints(x')';
        track_start(10, penOption);
        tic;
        [x, fval, info] = feval('sqp', x0', f, [], h, lb', ub', 500, 1e-10);
        results = add_result(results, 'sqp (Octave substitute, not fmincon)', label, x0, sl, x', ...
                             toc, track_stop(), fun, Truss, lim, sprintf('info %d', info));
    end

    % fminsearch (Nelder-Mead) on the lecture penalty function
    opts = optimset('MaxFunEvals', 20000, 'MaxIter', 20000, 'TolX', 1e-6, 'TolFun', 1e-8, 'Display', 'off');
    track_start(10, penOption);
    tic;
    [x, fval, flag] = fminsearch(penalised, x0, opts);
    results = add_result(results, 'fminsearch (penalty)', label, x0, sl, x, ...
                         toc, track_stop(), fun, Truss, lim, sprintf('exitflag %d', flag));
end

if useGA && hasGA
    set_seed(0);
    opts = optimoptions('ga', 'Display', 'off', 'PopulationSize', 100, 'MaxGenerations', 200);
    track_start(10, penOption);
    tic;
    [x, fval, flag] = ga(objective, 10, [], [], [], [], lb, ub, constraints, opts);
    results = add_result(results, 'ga', label, nan(1, 10), 'random', x, ...
                         toc, track_stop(), fun, Truss, lim, sprintf('exitflag %d', flag));
end
end

% ---------------------------------------------------------------------------
function tf = has_solver(name, licenseName)
% true when the solver can be called: it exists as a file or a built in
% (MATLAB toolbox solvers are files; RunMat provides them as built ins)
% and, where MATLAB's license check exists, its toolbox is licensed
tf = any(exist(name) == [2, 3, 5, 6]);
if tf && ~isempty(licenseName)
    try
        tf = feval('license', 'test', licenseName) ~= 0;
    catch
        tf = true;      % no license function (e.g. RunMat): nothing to check
    end
end
end

function F = objective_only(A, fun)
% weight / 1000, the first output of the lecture format problem
[F, G, H] = fun(A);
end

function [c, ceq] = physical_constraints(A, fun)
% stress and displacement constraints (bounds are given to the solver)
[F, G, H] = fun(A);
c = G(1:18);
ceq = [];
end

function P = penalised_value(A, fun, opt)
% the same penalised objective the lecture methods minimise (opt_obj)
[F, G, H] = fun(A);
P = penalty_value(F, G, H, opt.wf, opt.wg, opt.wh);
end

function results = add_result(results, method, label, x0, startLabel, x, t, hist, fun, Truss, lim, note)
% store one solver run (verified with the FEA) at the end of results
r = make_result(method, label, x0, startLabel, x, nan, fun, numel(hist.P), t, hist, Truss, lim, note);
if isempty(results)
    results = r;
else
    results(end + 1) = r;
end
end
