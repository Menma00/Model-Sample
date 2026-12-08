function [rounds, model, boxLim, Aall, Yall] = adaptive_refine(Astart, Aall, Yall, Truss, lim, option, maxRounds, nNew, tolViol)
% ADAPTIVE_REFINE  Improve the surrogate near its optimum (trust region style).
%
% The global regression has to fit stresses from about 1e3 to 1e6 psi, so
% it is least accurate near the optimum, where stresses sit at the 25 ksi
% limit. Each round:
%   1. put a box around the current design in reciprocal (1/A) space,
%      x = 1/A from 0.5*x_c to 1.5*x_c (i.e. A from A_c/1.5 to A_c/0.5),
%      clipped to the area bounds;
%   2. sample nNew Latin hypercube points in the box and run the FEA;
%   3. fit a new order 2 model in 1/A on every sample inside the box;
%   4. optimise that local model inside the box (powell + own parabolic);
%   5. verify the new optimum with the FEA.
% Stop when BOTH
%   (a) the surrogate's constraint error at its optimum is below tolViol,
%       i.e. the largest difference between the surrogate predicted and FEA
%       verified normalised constraints (stress and displacement ratios), and
%   (b) the optimum is not pressed against an edge of the trust region
%       (an edge that is tighter than the real bounds). If it is, the box
%       stopped the optimiser and the true optimum lies further out,
% or after maxRounds rounds.
%
% Inputs
%   Astart     : 1 x 10 starting design (the global surrogate optimum)
%   Aall, Yall : all FEA samples so far (areas and collect_data outputs)
%   Truss, lim : truss data and limits
%   option     : lecture option struct (accuracy, wf, wg, alpha, max)
%   maxRounds, nNew, tolViol : e.g. 3, 150, 0.02
% Outputs
%   rounds : struct array, one entry per round (box, A, Wsur, Wfea,
%            stress/displacement ratios, maxViol, conError, calls)
%   model  : the last local model;  boxLim : its trust region (as lim)
%   Aall, Yall : samples including the new ones

global num_called
centre = Astart;
rounds = struct([]);
for r = 1:maxRounds
    % ---- 1. trust region box in 1/A space ----
    xc = 1 ./ centre;
    Alo = max(1 ./ (1.5 * xc), lim.Amin);    % x = 1.5 xc gives the smallest A
    Ahi = min(1 ./ (0.5 * xc), lim.Amax);    % x = 0.5 xc gives the largest A
    % ---- 2. new LHS samples in the box (uniform in 1/A) ----
    Xnew = lhs_sample(nNew, 1 ./ Ahi, 1 ./ Alo);
    Anew = 1 ./ Xnew;
    Ynew = collect_data(Anew, Truss);
    Aall = [Aall; Anew];
    Yall = [Yall; Ynew];
    % ---- 3. local model on every sample inside the box ----
    inBox = all(Aall >= repmat(Alo, size(Aall, 1), 1) - 1e-12, 2) & ...
            all(Aall <= repmat(Ahi, size(Aall, 1), 1) + 1e-12, 2);
    model = fit_models(Aall(inBox, :), Yall(inBox, 1:18), 2, 'recip');
    % ---- 4. optimise the local model inside the box ----
    boxLim = lim;
    boxLim.Amin = Alo;
    boxLim.Amax = Ahi;
    fun = @(A) truss_surrogate(A, model, Truss, boxLim);
    opt = option;
    opt.one = @parabolic;
    opt.final = 0;
    opt.middle = 0;
    num_called = 0;
    x0 = min(max(centre, Alo), Ahi);
    [Aopt, P] = powell(fun, x0, opt);
    Aopt = min(max(Aopt, Alo), Ahi);         % remove tiny bound overshoot
    [F, G] = fun(Aopt);
    % ---- 5. verify with FEA ----
    v = verify_design(Aopt, Truss, lim);
    Truss.A = Aopt;
    [Wf, stressF, uF] = fea_full(Truss);
    Gfea = truss_constraints(Aopt, stressF, uF(1:8)', lim);
    conError = max(abs(G(1:18) - Gfea(1:18)));   % surrogate error at optimum
    rounds(r).round = r;
    rounds(r).Alo = Alo;
    rounds(r).Ahi = Ahi;
    rounds(r).nFit = sum(inBox);
    rounds(r).A = Aopt;
    rounds(r).Wsur = F * 1000;
    rounds(r).gmaxSur = max(G(1:18));
    rounds(r).Wfea = v.W;
    rounds(r).stressRatio = v.stressRatio;
    rounds(r).dispRatio = v.dispRatio;
    rounds(r).maxViol = v.maxViol;
    % count bars held by a trust region edge that is not a real bound
    tol = 1e-3;
    atLow = (Aopt <= Alo * (1 + tol)) & (Alo > lim.Amin * (1 + tol));
    atHigh = (Aopt >= Ahi * (1 - tol)) & (Ahi < lim.Amax * (1 - tol));
    nEdge = sum(atLow | atHigh);
    rounds(r).conError = conError;
    rounds(r).nEdge = nEdge;
    rounds(r).calls = num_called;
    fprintf('  round %d: %d pts, W_sur %.1f, W_FEA %.1f, stress %.4f, disp %.4f, viol %.4f, con. error %.4f, bars on box edge %d\n', ...
            r, sum(inBox), rounds(r).Wsur, v.W, v.stressRatio, v.dispRatio, v.maxViol, conError, nEdge);
    centre = Aopt;
    if conError < tolViol && nEdge == 0
        break;
    end
end
end
