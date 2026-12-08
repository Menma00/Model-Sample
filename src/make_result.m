function r = make_result(method, problem, x0, startLabel, A, P, fun, calls, t, hist, Truss, lim, note)
% MAKE_RESULT  Store one optimisation run in a struct with fixed fields
% (so results from different runners can be joined into one array), and
% verify the answer with the FEA.
%   method, problem, startLabel, note : text
%   x0 start point, A final design, P final penalised value (NaN if none)
%   fun  : the problem function the optimiser used (gives predicted W, G)
%   calls: problem function evaluations, t: run time (s), hist: history
%   Only hist.best (best penalised value after each evaluation, used for
%   the convergence plot) is kept: the full per-evaluation history of
%   every run made the results tens of MB, beyond what RunMat can pass
%   to a function handle.
[F, G] = fun(A);
r.method = method;
r.problem = problem;
r.start = x0;
r.startLabel = startLabel;
r.A = A;
r.P = P;
r.Wpred = F * 1000;
r.gmaxPred = max(G(1:18));
r.calls = calls;
r.time = t;
r.verify = verify_design(A, Truss, lim);
r.hist = struct('best', hist.best);
r.note = note;
fprintf('  %-36s start %-8s: W_pred %8.1f  W_FEA %8.1f  viol %6.3f  calls %6d  %6.1fs\n', ...
        method, startLabel, r.Wpred, r.verify.W, r.verify.maxViol, calls, t);
end
