function fig = new_figure(widthIn, heightIn)
% NEW_FIGURE  Invisible figure of a given size in inches, consistent style.
% Runtimes that do not support every figure property (e.g. RunMat) fall
% back to a plain invisible figure.
try
    fig = figure('visible', 'off', 'color', 'w', 'units', 'inches', ...
                 'position', [1, 1, widthIn, heightIn], ...
                 'paperunits', 'inches', 'paperposition', [0, 0, widthIn, heightIn]);
catch
    close('all');
    fig = figure('visible', 'off');
end
try
    set(fig, 'defaultaxesfontsize', 9);
    set(fig, 'defaulttextfontsize', 9);
catch
end
end
