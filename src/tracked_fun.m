function [F, G, H] = tracked_fun(x, fun)
% TRACKED_FUN  Calls a problem function and records every evaluation so
% that convergence histories can be plotted afterwards. The lecture
% optimisers only return the final point, so this is the least intrusive
% way to see their progress without editing them.
%
% Use:  track_start(option); f = @(x) tracked_fun(x, @myproblem);
%       ...run optimiser on f...;  hist = track_stop();
global TRACK
[F, G, H] = fun(x);
if ~isempty(TRACK) && TRACK.on
    TRACK.n = TRACK.n + 1;
    if TRACK.n > size(TRACK.x, 1)                  % grow storage in blocks
        TRACK.x = [TRACK.x; zeros(5000, size(TRACK.x, 2))];
        TRACK.P = [TRACK.P; zeros(5000, 1)];
        TRACK.F = [TRACK.F; zeros(5000, 1)];
        TRACK.gmax = [TRACK.gmax; zeros(5000, 1)];
    end
    TRACK.x(TRACK.n, :) = x(1:size(TRACK.x, 2));   % simplex appends F to x
    TRACK.F(TRACK.n) = F(1);
    TRACK.gmax(TRACK.n) = max(G);
    TRACK.P(TRACK.n) = penalty_value(F, G, H, TRACK.wf, TRACK.wg, TRACK.wh);
end
end
