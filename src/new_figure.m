function fig = new_figure(widthIn, heightIn)
% NEW_FIGURE  Invisible figure of a given size in inches, consistent style.
fig = figure('visible', 'off', 'color', 'w', 'units', 'inches', ...
             'position', [1, 1, widthIn, heightIn], ...
             'paperunits', 'inches', 'paperposition', [0, 0, widthIn, heightIn]);
set(fig, 'defaultaxesfontsize', 9);
set(fig, 'defaulttextfontsize', 9);
end
