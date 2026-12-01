function [F, G, H] = kink_fun(x)
% KINK_FUN  Test function F = |x| with its minimum on a kink at x = 0.
F = abs(x(1));
G = 0;
H = 0;
end
