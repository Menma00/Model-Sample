function print_1d_table(res)
% PRINT_1D_TABLE  Print 1D benchmark results as a markdown table.
fprintf('| Method | t found | F | Calls | abs error |\n|---|---|---|---|---|\n');
for k = 1:numel(res)
    fprintf('| %s | %.6f | %.6f | %d | %.2e |\n', res(k).name, res(k).t, ...
            res(k).F, res(k).calls, res(k).error);
end
end
