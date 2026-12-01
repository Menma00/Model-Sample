function [W, S, D] = fea_fixed(Truss, nShow)
% FEA_FIXED  Corrected version of lecture/fea.m with the same signature.
%
% The supplied lecture/fea.m returns the largest absolute bar STRAIN in its
% third output (labelled MaxDisp), not the largest nodal displacement.
% This version returns the true maximum absolute nodal displacement.
% All the analysis is done by fea_full.m.
%
% Inputs
%   Truss : lecture format truss struct (must contain Truss.A)
%   nShow : 1 to print displacements and stresses, 0 to stay quiet
% Outputs
%   W : weight (lb)
%   S : maximum absolute bar stress (psi)
%   D : maximum absolute nodal displacement (in)

if nargin < 2
    nShow = 0;
end
[W, stress, u] = fea_full(Truss);
S = max(abs(stress));
D = max(abs(u));

if nShow == 1
    nNode = size(Truss.Nodes, 1);
    fprintf('\n---------- Nodal displacements (in) ----------');
    fprintf('\nNode\tX\t\tY');
    for i = 1:nNode
        fprintf('\n%4d\t%10.4f\t%10.4f', i, u(2*i-1), u(2*i));
    end
    fprintf('\n---------- Bar stresses (psi, + tension) ----------');
    for e = 1:numel(stress)
        fprintf('\n%4d\t%12.1f', e, stress(e));
    end
    fprintf('\nW = %.2f lb, max |stress| = %.1f psi, max |u| = %.4f in\n', W, S, D);
end
end
