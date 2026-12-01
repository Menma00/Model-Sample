function [x, F] = parabolic(fun, x0, s, option)
% PARABOLIC  1D minimisation along a direction by successive parabolic
% (quadratic) interpolation, safeguarded with golden section steps.
% Same calling form as the lecture 1D methods (golden.m, halfinterval.m).
%
% Inputs
%   fun    : problem function in lecture format [F,G,H] = fun(x)
%   x0     : 1 x n starting point
%   s      : 1 x n search direction; we search the points x0 + t*s
%   option : lecture option struct (accuracy, max, weights wf/wg/wh)
% Outputs
%   x : 1 x n best point found along the line
%   F : penalised objective value at x (from the lecture opt_obj)
%
% Idea: near a minimum a smooth function looks like a parabola. Fit a
% parabola through three points that bracket the minimum, jump to the
% parabola's lowest point, and repeat with the three best points. When the
% fit cannot be trusted, take a golden section step instead (always safe).
% Every function value goes through opt_obj, which counts the calls in the
% global variable num_called.

eps = option.accuracy;          % required accuracy in the step length t
maxIter = option.max;           % safety limit on the number of iterations

% Value at the starting point (t = 0). The answer must never be worse.
f0 = opt_obj(fun, x0, s, 0, option);

% Step 1: bracket the minimum with the lecture routine, so that the
% minimum lies somewhere in [a, b].
[a, b] = interval(fun, x0, s, option);

% Step 2: choose a third point c inside the bracket (golden section point)
c = a + 0.382 * (b - a);
fa = opt_obj(fun, x0, s, a, option);
fb = opt_obj(fun, x0, s, b, option);
fc = opt_obj(fun, x0, s, c, option);
% interval.m searches outwards from t = 0, so t = 0 is often inside the
% bracket; if it is lower than the golden point, use it as the middle point
if a < 0 && b > 0 && f0 < fc
    c = 0;
    fc = f0;
end

% Make sure c is the lowest of the three points. If an end point is lower,
% the minimum is next to that end, so move c towards it (golden steps).
nFix = 0;
while (fc > fa || fc > fb) && nFix < 50
    if fa < fb
        b = c;  fb = fc;                % minimum is in [a, c]
    else
        a = c;  fa = fc;                % minimum is in [c, b]
    end
    c = a + 0.382 * (b - a);
    fc = opt_obj(fun, x0, s, c, option);
    nFix = nFix + 1;
end

% Step 3: successive parabolic interpolation
forceGolden = 0;    % set to 1 when the last parabolic step made poor progress
for iter = 1:maxIter
    if (b - a) < eps
        break;                          % bracket is already small enough
    end
    widthBefore = b - a;

    % Fit a parabola through (a,fa), (c,fc), (b,fb).
    % Its curvature is the second divided difference; it must be positive
    % (cup shaped) for the vertex to be a minimum.
    curvature = ((fb - fc) / (b - c) - (fc - fa) / (c - a)) / (b - a);
    num = (c - a)^2 * (fc - fb) - (c - b)^2 * (fc - fa);
    den = (c - a) * (fc - fb) - (c - b) * (fc - fa);

    useGolden = 1;
    if forceGolden == 0 && curvature > 0 && abs(den) > 1e-300
        u = c - 0.5 * num / den;        % vertex (lowest point) of the parabola
        if u > a && u < b               % accept it only inside the bracket
            if abs(u - c) < eps
                % The parabola says the minimum is within eps of c, which
                % is already our best point: converged.
                break;
            end
            useGolden = 0;
        end
    end
    if useGolden == 1
        % safeguard: golden section step into the larger of the two parts
        if (b - c) > (c - a)
            u = c + 0.382 * (b - c);
        else
            u = c - 0.382 * (c - a);
        end
    end

    fu = opt_obj(fun, x0, s, u, option);

    % Keep the three points that still bracket the minimum, with the
    % lowest value in the middle.
    if u < c
        if fu < fc
            b = c;  fb = fc;            % new triple a < u < c
            c = u;  fc = fu;
        else
            a = u;  fa = fu;            % new triple u < c < b
        end
    else
        if fu < fc
            a = c;  fa = fc;            % new triple c < u < b
            c = u;  fc = fu;
        else
            b = u;  fb = fu;            % new triple a < c < u
        end
    end

    % Safeguard against slow one sided convergence: if a parabolic step
    % shrank the bracket less than a golden section step would have (to
    % 61.8% of its width), the next step is a golden section step. This
    % matters at kinks, e.g. where a penalty term switches on.
    if useGolden == 0 && (b - a) > 0.618 * widthBefore
        forceGolden = 1;
    else
        forceGolden = 0;
    end
end

% Step 4: the best point found is c, unless the start point was better
% (possible when the minimum sits exactly on a kink at t = 0, e.g. on a
% bound constraint): then stay where we are
if f0 < fc
    c = 0;
end
x = x0 + c * s;
F = opt_obj(fun, x, s, 0, option);
end
