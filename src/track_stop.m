function hist = track_stop()
% TRACK_STOP  Stop recording and return the history.
% hist.x (calls x n), hist.P penalised objective, hist.F objective,
% hist.gmax largest constraint value, hist.best best P found so far.
global TRACK
n = TRACK.n;
hist.x = TRACK.x(1:n, :);
hist.P = TRACK.P(1:n);
hist.F = TRACK.F(1:n);
hist.gmax = TRACK.gmax(1:n);
hist.best = cummin(hist.P);
TRACK.on = 0;
end
