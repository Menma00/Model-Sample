function figs = make_figures(Truss, lim, M, B, O, resultsDir)
% MAKE_FIGURES  Produce every figure for the report (300 dpi PNG).
% Output: figs, n x 2 cell array {file name, one line description}.
figs = {};
f = @(name) fullfile(resultsDir, name);
names = output_names();

% ---- 1. truss geometry ----
fig = new_figure(6.5, 3.6);
hold on;
for e = 1:size(Truss.Elements, 1)
    n = Truss.Elements(e, :);
    plot(Truss.Nodes(n, 1), Truss.Nodes(n, 2), 'b-', 'linewidth', 1.5);
    xy = Truss.Nodes(n(1), :) + 0.3 * (Truss.Nodes(n(2), :) - Truss.Nodes(n(1), :));   % 30% along the bar
    text(xy(1) + 6, xy(2) + 10, sprintf('%d', e), 'color', 'b');
end
plot(Truss.Nodes(:, 1), Truss.Nodes(:, 2), 'ko', 'markerfacecolor', 'w', 'markersize', 6);
for i = 1:size(Truss.Nodes, 1)
    text(Truss.Nodes(i, 1) + 10, Truss.Nodes(i, 2) - 18, sprintf('N%d', i), 'fontweight', 'bold');
end
for i = 1:size(Truss.Loads, 1)
    node = ceil(Truss.Loads(i, 1) / 2);
    P = Truss.Loads(i, 2);
    L = 60 * sign(P);
    % arrow from the node in the direction of the load
    quiver(Truss.Nodes(node, 1), Truss.Nodes(node, 2), 0, L, 0, 'r', 'linewidth', 1.5, 'maxheadsize', 0.8);
    text(Truss.Nodes(node, 1) + 8, Truss.Nodes(node, 2) + L * 1.1, sprintf('%.0f lb', P), 'color', 'r', 'fontsize', 8);
end
plot([-25, -25], [-20, 380], 'k-', 'linewidth', 3);       % wall at the pinned nodes
axis equal; xlim([-60, 800]); ylim([-110, 470]);
xlabel('x (in)'); ylabel('y (in)');
title('10 bar truss: node (N) and bar numbers, loads; nodes 5 and 6 pinned');
box on;
save_figure(fig, f('fig01_truss_geometry.png'));
figs(end + 1, :) = {'fig01_truss_geometry.png', 'Truss geometry with node and bar numbers, supports and applied loads.'};

% ---- 2. DoE coverage: histogram of log10(A) per variable ----
fig = new_figure(7, 3.6);
edges = linspace(log10(lim.Amin), log10(lim.Amax), 11);
for j = 1:10
    subplot(2, 5, j);
    ct = histc(log10(M.At(:, j)), edges);
    cv = histc(log10(M.Av(:, j)), edges);
    bar(edges(1:end-1) + diff(edges) / 2, [ct(1:end-1), cv(1:end-1)], 'grouped');
    xlabel(sprintf('log_{10}(A_{%d} / in^2)', j));
    if j == 1 || j == 6
        ylabel('count');
    end
    xlim([log10(lim.Amin), log10(lim.Amax)]);
end
legend({'training (300)', 'validation (100)'}, 'location', 'northoutside');
save_figure(fig, f('fig02_doe_histograms.png'));
figs(end + 1, :) = {'fig02_doe_histograms.png', 'Latin hypercube coverage: samples per log-area slice for every bar (training and validation).'};

% ---- 3. DoE coverage: pairwise scatter ----
fig = new_figure(7, 2.6);
pairs = [1, 2; 3, 4; 5, 6];
for p = 1:3
    subplot(1, 3, p);
    loglog(M.At(:, pairs(p, 1)), M.At(:, pairs(p, 2)), 'b.', M.Av(:, pairs(p, 1)), M.Av(:, pairs(p, 2)), 'ro', 'markersize', 3);
    xlabel(sprintf('A_{%d} (in^2)', pairs(p, 1)));
    ylabel(sprintf('A_{%d} (in^2)', pairs(p, 2)));
    axis([lim.Amin, lim.Amax, lim.Amin, lim.Amax]);
end
legend({'training', 'validation'}, 'location', 'southeast');
save_figure(fig, f('fig03_doe_scatter.png'));
figs(end + 1, :) = {'fig03_doe_scatter.png', 'Pairwise scatter of sampled areas (log axes) showing space filling design.'};

% ---- 4. predicted vs actual on the validation set: 1/A vs A ----
fig = new_figure(7, 6);
groups = {1:10, 'stress', 'ksi', 1e-3; 11:18, 'displacement', 'in', 1};   % stress plotted in ksi
cols = [1, 3];                     % variants: 1/A order 2 and A order 2
for g = 1:2
    idx = groups{g, 1};
    for c = 1:2
        v = cols(c);
        Yhat = predict_model(M.models{v}, M.Av);
        act = M.Yv(:, idx) * groups{g, 4};
        pre = Yhat(:, idx) * groups{g, 4};
        subplot(2, 2, (g - 1) * 2 + c);
        plot(act(:), pre(:), '.', 'markersize', 4);
        hold on;
        lims = [min(act(:)), max(act(:))];
        plot(lims, lims, 'k-');
        xlabel(sprintf('FEA %s (%s)', groups{g, 2}, groups{g, 3}));
        ylabel(sprintf('predicted %s (%s)', groups{g, 2}, groups{g, 3}));
        title(sprintf('%s, mean val. R^2 = %.3f', M.variantNames{v}, mean(M.R2val(v, idx))));
        axis tight;
    end
end
save_figure(fig, f('fig04_pred_vs_actual.png'));
figs(end + 1, :) = {'fig04_pred_vs_actual.png', 'Validation set: predicted vs FEA stress and displacement, quadratic in 1/A (left) vs quadratic in A (right).'};

% ---- 5. residuals of the worst 1/A order 2 model ----
[worstR2, worst] = min(M.R2val(1, :));
Yhat = predict_model(M.models{1}, M.Av);
res = M.Yv(:, worst) - Yhat(:, worst);
fig = new_figure(7, 3.4);
if worst <= 10
    unit = 'psi';
else
    unit = 'in';
end
subplot(1, 2, 1);
plot(Yhat(:, worst), res, 'b.');
hold on; plot(xlim, [0, 0], 'k-');
xlabel(sprintf('predicted %s (%s)', names{worst}, unit));
ylabel(sprintf('residual (%s)', unit));
title(sprintf('worst model: %s, val. R^2 = %.3f', names{worst}, worstR2));
subplot(1, 2, 2);
semilogx(min(M.Av, [], 2), res, 'b.');
hold on; plot([lim.Amin, lim.Amax], [0, 0], 'k-');
xlabel('smallest bar area in the design (in^2)');
ylabel(sprintf('residual (%s)', unit));
title('residual vs smallest area');
save_figure(fig, f('fig05_residuals_worst.png'));
figs(end + 1, :) = {'fig05_residuals_worst.png', sprintf('Residuals of the worst 1/A quadratic model (%s) on the validation set.', names{worst})};

% ---- 6. 1D convergence: error of best point vs function calls ----
fig = new_figure(7, 3.4);
probs = {B.hist1, B.tStar1, 'lecture fun1 (x* = 2)'; B.hist2, B.tStar2, 'truss line search'};
styles = {'r-o', 'b-s', 'g-^', 'm-d'};
for p = 1:2
    subplot(1, 2, p);
    H = probs{p, 1};
    for k = 1:4
        err = zeros(numel(H{k}.P), 1);
        bestP = inf;
        bestT = NaN;
        for i = 1:numel(H{k}.P)
            if H{k}.P(i) < bestP
                bestP = H{k}.P(i);
                bestT = H{k}.t(i);
            end
            err(i) = abs(bestT - probs{p, 2});
        end
        semilogy(1:numel(err), max(err, 1e-12), styles{k}, 'markersize', 3);
        hold on;
    end
    xlabel('function calls');
    ylabel('|t_{best} - t^*|');
    title(probs{p, 3});
end
legend({B.res1.name}, 'location', 'northeast');
save_figure(fig, f('fig06_1d_convergence.png'));
figs(end + 1, :) = {'fig06_1d_convergence.png', '1D methods: error of the best point found vs number of function calls.'};

% ---- 7. nD convergence: best penalised objective vs calls ----
fig = new_figure(7, 3.8);
sets = {O.resG, 'all 10', 'global surrogate'; O.resD, 'all 10', 'direct FEA'};
for p = 1:2
    subplot(1, 2, p);
    R = sets{p, 1};
    leg = {};
    for i = 1:numel(R)
        if ~strcmp(R(i).startLabel, sets{p, 2})
            continue;
        end
        h = R(i).hist;
        loglog(1:numel(h.best), 1000 * h.best, '-', 'linewidth', 1);
        hold on;
        leg{end + 1} = R(i).method;
    end
    xlabel('function evaluations');
    ylabel('best penalised objective (lb)');
    title(sprintf('%s, start all A = 10', sets{p, 3}));
end
legend(leg, 'location', 'northeast', 'fontsize', 6);
save_figure(fig, f('fig07_nd_convergence.png'));
figs(end + 1, :) = {'fig07_nd_convergence.png', 'nD methods: best penalised weight found vs evaluations (global surrogate and direct FEA).'};

% ---- 8. adaptive refinement history ----
fig = new_figure(7, 3.8);
nr = numel(O.rounds);
subplot(1, 2, 1);
plot(1:nr, [O.rounds.Wfea], 'b-o', [1, nr], O.ref.verify.W * [1, 1], 'k--');
xlabel('refinement round'); ylabel('FEA verified weight (lb)');
legend({'surrogate optimum', 'direct FEA optimum'}, 'location', 'southeast');
subplot(1, 2, 2);
semilogy(1:nr, max([O.rounds.conError], 1e-5), 'b-o', 1:nr, max([O.rounds.maxViol], 1e-5), 'r-s', [1, nr], [0.02, 0.02], 'k--');
xlabel('refinement round'); ylabel('fraction of limit');
legend({'surrogate constraint error', 'FEA constraint violation', '2% target'}, 'location', 'southwest', 'fontsize', 7);
save_figure(fig, f('fig08_refinement.png'));
figs(end + 1, :) = {'fig08_refinement.png', 'Adaptive refinement: FEA verified weight, surrogate error and violation per round (a value of zero is drawn at 1e-5).'};

% ---- 9. optimal designs drawn to scale ----
fig = new_figure(7, 6);
finalA = O.rounds(end).A;
designs = {finalA, sprintf('refined surrogate optimum, W = %.1f lb', O.rounds(end).Wfea); ...
           O.ref.A, sprintf('direct FEA optimum (%s), W = %.1f lb', O.ref.method, O.ref.verify.W)};
for p = 1:2
    subplot(2, 1, p);
    T = Truss;
    T.A = designs{p, 1};
    [W, stress] = fea_full(T);
    draw_truss(Truss, designs{p, 1}, abs(stress) / lim.sigma, designs{p, 2});
end
save_figure(fig, f('fig09_optimal_truss.png'));
figs(end + 1, :) = {'fig09_optimal_truss.png', 'Optimal designs: line width proportional to area, colour = stress ratio.'};

% ---- 10. bar chart of optimal areas ----
fig = new_figure(6.5, 3);
globalA = O.refineStart;
bar(1:10, [globalA; finalA; O.ref.A]', 'grouped');
xlabel('bar number'); ylabel('area (in^2)');
legend({'global surrogate optimum', 'refined surrogate optimum', 'direct FEA optimum'}, 'location', 'northeast');
title('Optimal bar areas');
save_figure(fig, f('fig10_area_comparison.png'));
figs(end + 1, :) = {'fig10_area_comparison.png', 'Optimal areas: global surrogate, refined surrogate and direct FEA optima.'};
end
