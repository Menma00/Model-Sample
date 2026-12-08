function save_figure(fig, fileName)
% SAVE_FIGURE  Save a figure as a 300 dpi PNG and close it.
print(fig, fileName, '-dpng', '-r300');
close(fig);
end
