function [res, hist] = run_1d_benchmark(fun, x0, s, tStar, option)
% RUN_1D_BENCHMARK  Run the four 1D line search methods on one line.
%
% Inputs
%   fun      : problem function in lecture format [F,G,H] = fun(x)
%   x0, s    : start point and search direction (s should be unit length
%              so the step t is in the units of x)
%   tStar    : exact minimising step along the line (for the error)
%   option   : lecture option struct given to every method (accuracy,
%              penalty weights wf/wg); missing fields get lecture defaults
% Outputs
%   res  : struct array, one entry per method, fields
%          name, t (step found), F (penalised value), calls, error = |t - tStar|
%   hist : cell array of histories (from track_stop) for the convergence plot

global num_called
methods = {@parabolic, @golden, @halfinterval, @newton1};
names = {'parabolic (own)', 'golden', 'halfinterval', 'newton1'};

option.max = 100;
option.middle = 0;
option.final = 0;
option = opt_init_option(option, fun, x0);

hist = cell(1, numel(methods));
for k = 1:numel(methods)
    tracked = @(x) tracked_fun(x, fun);
    track_start(numel(x0), option);
    num_called = 0;
    [x, F] = methods{k}(tracked, x0, s, option);
    hist{k} = track_stop();
    hist{k}.t = (hist{k}.x - repmat(x0, size(hist{k}.x, 1), 1)) * s' / (s * s');
    t = (x - x0) * s' / (s * s');            % step length actually taken
    res(k).name = names{k};
    res(k).t = t;
    res(k).F = F;
    res(k).calls = num_called;
    res(k).error = abs(t - tStar);
end
end
