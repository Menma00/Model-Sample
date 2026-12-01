function track_start(nx, option)
% TRACK_START  Start recording evaluations made through tracked_fun.
% nx: number of design variables; option: struct with weights wf, wg, wh
% (scalars are fine, as in the lecture code).
global TRACK
TRACK.on = 1;
TRACK.n = 0;
TRACK.x = zeros(5000, nx);
TRACK.P = zeros(5000, 1);
TRACK.F = zeros(5000, 1);
TRACK.gmax = zeros(5000, 1);
TRACK.wf = option.wf;
TRACK.wg = option.wg;
TRACK.wh = option.wh;
end
