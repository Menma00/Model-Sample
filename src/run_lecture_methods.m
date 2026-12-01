function results = run_lecture_methods(fun, starts, startLabels, baseOption, Truss, lim, label)
% RUN_LECTURE_METHODS  Run the lecture nD optimisers (and powell) from
% every starting point and verify each answer with the FEA.
%
% Inputs
%   fun        : problem in lecture format (surrogate or direct FEA)
%   starts     : k x 10 starting points, one per row
%   startLabels: k names for the starting points (for the tables)
%   baseOption : option struct (accuracy, wf, wg, max ...)
%   Truss, lim : truss data and limits (for FEA verification)
%   label      : text describing the problem (e.g. 'global surrogate')
% Output
%   results : struct array, one entry per (method, start); see make_result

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
        one = make_result(runs{r, 1}, label, x0, startLabels{k}, x, P, fun, ...
                          num_called, t, hist, Truss, lim, '');
        if isempty(results)
            results = one;
        else
            results(end + 1) = one;
        end
    end
end
end
