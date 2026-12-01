function v = verify_design(A, Truss, lim)
% VERIFY_DESIGN  Check a design with the full FEA (the "truth").
% Input  A : 1 x 10 bar areas (in^2)
% Output v : struct with
%   W          weight (lb)
%   stressRatio max |sigma| / sigma_allow   (feasible if <= 1)
%   dispRatio   max |u| / u_allow           (feasible if <= 1)
%   boundOK     1 if every area is within [Amin, Amax]
%   maxViol     largest violation of any constraint, as a fraction
%               (0 means feasible; 0.03 means 3% over a limit)
%   feasible    1 if maxViol <= 0.01 (1% tolerance, see results log)
Truss.A = A;
[W, stress, u] = fea_full(Truss);
v.W = W;
v.stressRatio = max(abs(stress)) / lim.sigma;
v.dispRatio = max(abs(u)) / lim.disp;
lowViol = max((lim.Amin - A) ./ lim.Amin);
highViol = max(A ./ lim.Amax - 1);
v.boundOK = (lowViol <= 1e-9) && (highViol <= 1e-9);
v.maxViol = max([0, v.stressRatio - 1, v.dispRatio - 1, lowViol, highViol]);
v.feasible = v.maxViol <= 0.01;
end
