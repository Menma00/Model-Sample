function [fun, x0, s, tStar, option] = truss_line_problem()
% TRUSS_LINE_PROBLEM  One line search taken from the truss problem, used to
% benchmark the 1D methods on a realistic function.
% The line starts at all areas = 10 in^2 and follows the steepest descent
% direction of the penalised FEA problem (weights wf = 1, wg = 1000).
% Outputs: fun (lecture format), x0, unit direction s, exact step tStar,
% option (accuracy and penalty weights used to define the line function).
[Truss, lim] = truss_config();
fun = @(A) truss_direct(A, Truss, lim);
x0 = 10 * ones(1, 10);
option.accuracy = 1e-4;
option.wf = 1;
option.wg = 1000;
option = opt_init_option(option, fun, x0);
g = getGradient(fun, x0, option, 0);     % lecture forward difference gradient
s = -g / norm(g);                        % unit steepest descent direction

% Exact minimiser along the line, independent of the methods tested:
% a fine grid over the bracket from the lecture interval routine, then
% fminbnd (base MATLAB/Octave) around the best grid point.
[a, b] = interval(fun, x0, s, option);
phi = @(t) opt_obj(fun, x0, s, t, option);
tGrid = linspace(a, b, 401);
pGrid = zeros(size(tGrid));
for i = 1:numel(tGrid)
    pGrid(i) = phi(tGrid(i));
end
[pMin, iMin] = min(pGrid);
dt = tGrid(2) - tGrid(1);
tStar = fminbnd(phi, tGrid(iMin) - dt, tGrid(iMin) + dt, optimset('TolX', 1e-12));
end
