function [x, F] = powell(fun, x0, option)
% POWELL  Powell's conjugate direction method (no derivatives needed).
% Written in the style of the lecture nD methods (hj.m, gradient.m); the
% lecture framework names powell as its default nD method but the file
% was not supplied.
%
% Inputs
%   fun    : problem in lecture format [F,G,H] = fun(x)
%   x0     : 1 x n starting point
%   option : lecture option struct; option.one is the 1D line search
%            used along every direction (e.g. @parabolic, @golden)
% Outputs
%   x : best point found, F : its penalised objective value
%
% One cycle: do a line search along each of the n directions in turn,
% then along the overall move d made in that cycle. d replaces the oldest
% direction. For a quadratic function the directions become conjugate and
% the method converges in about n cycles. If a cycle makes no progress the
% directions are reset to the coordinate axes; the method stops only when
% a cycle along the coordinate axes also makes no progress.

option = opt_init_option(option, fun, x0);
opt1 = option.one;                   % 1D method used for line searches
eps = option.accuracy;
n = numel(x0);

S = eye(n);                          % search directions, one per row
x = x0;
F = opt_obj(fun, x, x, 0, option);

for cycle = 1:option.max
    xStart = x;
    FStart = F;
    for i = 1:n
        [x, F] = opt1(fun, x, S(i, :), option);   % search along direction i
    end
    d = x - xStart;                  % overall move in this cycle
    if norm(d) < eps
        if isequal(S, eye(n))
            break;                   % even the coordinate directions fail: converged
        end
        % the direction set may have become (nearly) dependent and blind to
        % some directions: restart from the coordinate directions
        S = eye(n);
        continue;
    end
    % new direction: the overall move; it replaces the oldest direction
    S = [S(2:n, :); d / norm(d)];
    [x, F] = opt1(fun, x, S(n, :), option);
    % every n cycles, reset to the coordinate directions so the set of
    % directions cannot become (nearly) linearly dependent
    if mod(cycle, n) == 0
        S = eye(n);
    end
    if abs(FStart - F) < 1e-12 * max(1, abs(F)) && norm(x - xStart) < eps
        break;
    end
    if option.middle
        opt_out_middle(cycle, x, F, '=');
    end
end
if option.final
    fprintf('\n\nThe optimal solution is \n');
    opt_out_middle(0, x, F, '*');
end
end
