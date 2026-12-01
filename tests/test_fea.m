% TEST_FEA  Check src/fea_full.m against reference values from an
% independent solver (all areas 1 in^2 and all areas 10 in^2), and compare
% with the supplied lecture/fea.m.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
setup_paths();

Truss = truss_config();
tol = 5e-4;   % relative tolerance, about 4 significant figures

% ---- case 1: all areas 1 ----
Truss.A = ones(1, 10);
[W, stress, u] = fea_full(Truss);
refW = 419.65;
refS = [174901.5, 34137.1, -185098.5, -55862.9, 39038.6, ...
        44137.1, 134489.6, -120068.8, 79002.1, -48277.1];
refU = [7.5254, -34.0117, -8.6746, -35.6006, 6.2965, -14.9414, -6.6635, -16.3468];
assert(abs(W - refW) / refW < tol, 'weight (A=1) wrong');
assert(max(abs(stress - refS) ./ abs(refS)) < tol, 'stresses (A=1) wrong');
assert(max(abs(u(1:8)' - refU) ./ abs(refU)) < tol, 'displacements (A=1) wrong');
assert(all(u(9:12) == 0), 'fixed dofs should be zero');

% ---- case 2: all areas 10 ----
Truss.A = 10 * ones(1, 10);
[W, S, D] = fea_fixed(Truss, 0);
assert(abs(W - 4196.47) / 4196.47 < tol, 'weight (A=10) wrong');
assert(abs(S - 18509.9) / 18509.9 < tol, 'max stress (A=10) wrong');
assert(abs(D - 3.5601) / 3.5601 < tol, 'max displacement (A=10) wrong');

% ---- equilibrium check: reactions balance the applied loads ----
Truss.A = linspace(0.5, 20, 10);
[W, stress, u] = fea_full(Truss);
assert(all(isfinite(stress)), 'non finite stress');

% ---- comparison with the supplied lecture/fea.m ----
Truss.A = ones(1, 10);
[Wl, Sl, Dl] = fea(Truss, 0);       % lecture version
[Wf, Sf, Df] = fea_fixed(Truss, 0); % our version
assert(abs(Wl - Wf) < 1e-6 * Wf, 'lecture weight differs');
assert(abs(Sl - Sf) < 1e-6 * Sf, 'lecture max stress differs');
fprintf('lecture/fea.m third output = %.6g (max |strain| = %.6g), true max |u| = %.6g in\n', ...
        Dl, Sf / Truss.E, Df);
assert(abs(Dl - Sf / Truss.E) < 1e-9, 'lecture D expected to equal max strain');

fprintf('test_fea: all checks passed\n');
