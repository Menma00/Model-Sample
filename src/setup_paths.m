function root = setup_paths()
% SETUP_PATHS  Add the project folders to the search path.
% lecture/ holds the supplied code, src/ the new code, tests/ the tests.
% compat/ holds small shims for functions GNU Octave lacks; it is added
% only under Octave so MATLAB never sees it.
% Output: root, the project root folder.

root = fileparts(fileparts(mfilename('fullpath')));
if exist('OCTAVE_VERSION', 'builtin')
    % lecture/gradient.m deliberately shares its name with a built in
    % function; hide Octave's warning about that
    warning('off', 'Octave:shadowed-function');
end
addpath(fullfile(root, 'lecture'));
addpath(fullfile(root, 'src'));
addpath(fullfile(root, 'tests'));
if exist('OCTAVE_VERSION', 'builtin')
    addpath(fullfile(root, 'compat'));
    % With no screen (e.g. a cloud test machine) Octave can only draw
    % figures through gnuplot
    if isempty(getenv('DISPLAY')) && any(strcmp(available_graphics_toolkits(), 'gnuplot'))
        warning('off', 'Octave:gnuplot-graphics');
        graphics_toolkit('gnuplot');
    end
end
end
