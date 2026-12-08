% TEST_1D  Benchmark of the 1D line searches (parabolic = own method,
% golden, halfinterval, newton1) on lecture/fun1.m and on a line from the
% truss problem. Prints a table and checks the parabolic method.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
setup_paths();
global num_called

% ---- problem 1: lecture fun1, F = x^2 - 4x + 5, minimum at x = 2 ----
opt1.accuracy = 1e-4;
res1 = run_1d_benchmark(@fun1, 0, 1, 2, opt1);
fprintf('\nfun1 (minimum at x = 2), start x = 0, accuracy 1e-4\n');
print_1d_table(res1);
assert(res1(1).error < 1e-4, 'parabolic did not find x = 2 on fun1');

% ---- problem 2: a line search from the truss problem ----
[fun, x0, s, tStar, opt2] = truss_line_problem();
res2 = run_1d_benchmark(fun, x0, s, tStar, opt2);
fprintf('\nTruss line search from A = 10, steepest descent direction, t* = %.6f\n', tStar);
print_1d_table(res2);
assert(res2(1).error < 1e-3, 'parabolic inaccurate on truss line');
assert(res2(1).calls < res2(2).calls, 'parabolic should need fewer calls than golden');

% ---- problem 3: minimum exactly on a kink at the start point ----
% The answer must never be worse than the starting point.
opt3.accuracy = 1e-4;
opt3 = opt_init_option(opt3, @kink_fun, 0);
[x3, F3] = parabolic(@kink_fun, 0, 1, opt3);
assert(F3 <= 1e-12, 'parabolic moved away from a minimum at the start point');

fprintf('test_1d: all checks passed\n');
