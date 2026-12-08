function B = stage_1d(resultsDir)
% STAGE_1D  Benchmark of the 1D line searches (Task 2): the own parabolic
% interpolation method against the lecture golden, halfinterval and
% newton1, on lecture/fun1.m and on a line search from the truss problem.
% Output struct B: res1/hist1 (fun1), res2/hist2 (truss line), tStar2.
% Writes onedim_benchmark.csv.

opt1.accuracy = 1e-4;
[B.res1, B.hist1] = run_1d_benchmark(@fun1, 0, 1, 2, opt1);
% (plain variables first: RunMat cannot yet assign several outputs
% straight into struct fields when an input is a struct field too)
[fun, x0, s, tStar2, opt2] = truss_line_problem();
[res2, hist2] = run_1d_benchmark(fun, x0, s, tStar2, opt2);
B.tStar2 = tStar2;
B.res2 = res2;
B.hist2 = hist2;
B.tStar1 = 2;

fprintf('\n  fun1 (minimum at x = 2):\n');
print_1d_table(B.res1);
fprintf('\n  truss line search (t* = %.6f):\n', B.tStar2);
print_1d_table(B.res2);

rows = zeros(8, 6);
for k = 1:4
    rows(k, :) = [1, k, B.res1(k).t, B.res1(k).F, B.res1(k).calls, B.res1(k).error];
    rows(4 + k, :) = [2, k, B.res2(k).t, B.res2(k).F, B.res2(k).calls, B.res2(k).error];
end
write_csv(fullfile(resultsDir, 'onedim_benchmark.csv'), ...
          {'problem', 'method', 't_found', 'F', 'calls', 'abs_error'}, rows);
end
