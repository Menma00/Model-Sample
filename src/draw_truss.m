function draw_truss(Truss, A, ratio, titleText)
% DRAW_TRUSS  Draw a truss design in the current axes.
% Line width is proportional to bar area and colour shows the stress
% ratio |sigma| / sigma_allow (0 = blue, 1 = red).
%   A     : 1 x 10 areas (in^2);  ratio : 1 x 10 stress ratios
cmap = jet(256);
hold on;
for e = 1:size(Truss.Elements, 1)
    n = Truss.Elements(e, :);
    x = Truss.Nodes(n, 1);
    y = Truss.Nodes(n, 2);
    k = 1 + round(255 * min(max(ratio(e), 0), 1));
    lw = 0.5 + 7 * A(e) / max(A);
    plot(x, y, '-', 'color', cmap(k, :), 'linewidth', lw);
    % label 30% of the way along the bar so crossing diagonals do not overlap
    text(x(1) + 0.3 * (x(2) - x(1)) + 8, y(1) + 0.3 * (y(2) - y(1)) + 12, ...
         sprintf('%d: %.2f', e, A(e)), 'fontsize', 7);
end
plot(Truss.Nodes(:, 1), Truss.Nodes(:, 2), 'ko', 'markerfacecolor', 'k', 'markersize', 3);
colormap(jet(256));
set(gca, 'clim', [0, 1]);
cb = colorbar;
ylabel(cb, '|\sigma| / \sigma_{allow}');
axis equal;
xlim([-60, 800]);
ylim([-60, 420]);
xlabel('x (in)');
ylabel('y (in)');
title(titleText);
box on;
end
