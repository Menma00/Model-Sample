function results = run_lecture_methods(fun, starts, baseOption, Truss, lim, label)
% RUN_LECTURE_METHODS  Run the lecture nD optimisers (and powell) from
% every starting point and verify each answer with the FEA.
%
% Inputs
%   fun        : problem in lecture format (surrogate or direct FEA)
%   starts     : k x 10 starting points, one per row
%   baseOption : option struct (accuracy, wf, wg, max ...)
%   Truss, lim : truss data and limits (for FEA verification)
%   label      : text describing the problem (e.g. 'global surrogate')
% Output
%   results : struct array, one entry per (method, start) with fields
%             method, start, A, P (penalised objective), Wpred (weight the
%             optimiser believes), calls, time, verify (from verify_design),
%             hist (convergence history), problem

global num_called
% {name, nD function, 1D method (or empty), option.max}
% option.max limits iterations (gradient, simplex), cycles (powell) and
% parabolic/newton1 iterations inside a line search.
runs = {
  'gradient + parabolic (own)', @gradient, @parabolic,    200;
  'gradient + golden',          @gradient, @golden,       200;
  'gradient + halfinterval',    @gradient, @halfinterval, 200;
  'powell + parabolic (own)',   @powell,   @parabolic,    100;
  'powell + golden',            @powell,   @golden,       100;
  'hj (Hooke-Jeeves)',          @hj,       [],            100;
  'simplex',                    @simplex,  [],            5000};

results = struct([]);
for k = 1:size(starts, 1)
    x0 = starts(k, :);
    for r = 1:size(runs, 1)
        option = baseOption;
        option.middle = 0;
        option.final = 0;
        option.max = runs{r, 4};
        if ~isempty(runs{r, 3})
            option.one = runs{r, 3};
        end
        option = opt_init_option(option, fun, x0);
        tracked = @(x) tracked_fun(x, fun);
        track_start(numel(x0), option);
        num_called = 0;
        set_seed(0);                      % simplex uses rand
        tic;
        [x, P] = runs{r, 2}(tracked, x0, option);
        t = toc;
        hist = track_stop();
        [F, G] = fun(x);

        i = numel(results) + 1;
        results(i).method = runs{r, 1};
        results(i).problem = label;
        results(i).start = x0;
        results(i).A = x;
        results(i).P = P;
        results(i).Wpred = F * 1000;
        results(i).gmaxPred = max(G);
        results(i).calls = num_called;
        results(i).time = t;
        results(i).verify = verify_design(x, Truss, lim);
        results(i).hist = hist;
        fprintf('  %-28s start %5.1f: W_pred %8.1f  W_FEA %8.1f  viol %6.3f  calls %6d  %.1fs\n', ...
                runs{r, 1}, x0(1), results(i).Wpred, results(i).verify.W, ...
                results(i).verify.maxViol, num_called, t);
    end
end
end
