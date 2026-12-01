function [W, stress, u, L] = fea_full(Truss)
% FEA_FULL  Linear static analysis of a 2D pin jointed truss
%           (direct stiffness method with 2 node bar elements).
%
% Input
%   Truss : struct in the lecture format with fields
%           Nodes (nNode x 2), Elements (nElem x 2), Fixed (list of dofs),
%           E, Density (scalars), Loads ([dof, force] rows), A (1 x nElem)
% Outputs
%   W      : total weight = density * sum(A_e * L_e)            (lb)
%   stress : 1 x nElem axial stress in each bar, + is tension   (psi)
%   u      : column vector of all nodal displacements, 2 per node (in)
%            ordered [u1x u1y u2x u2y ...]; fixed dofs are zero
%   L      : 1 x nElem bar lengths (in)

nNode = size(Truss.Nodes, 1);
nElem = size(Truss.Elements, 1);
nDof  = 2 * nNode;               % two dofs (x, y) per node

K = zeros(nDof, nDof);           % global stiffness matrix
F = zeros(nDof, 1);              % global load vector
L = zeros(1, nElem);
c = zeros(1, nElem);             % direction cosines
s = zeros(1, nElem);
W = 0;

% ---- assemble the global stiffness matrix -------------------------------
for e = 1:nElem
    n1 = Truss.Elements(e, 1);
    n2 = Truss.Elements(e, 2);
    dx = Truss.Nodes(n2, 1) - Truss.Nodes(n1, 1);
    dy = Truss.Nodes(n2, 2) - Truss.Nodes(n1, 2);
    L(e) = sqrt(dx^2 + dy^2);
    c(e) = dx / L(e);            % cos of the bar angle
    s(e) = dy / L(e);            % sin of the bar angle

    % element stiffness in global axes: (EA/L) * [T' T] form
    k = Truss.E * Truss.A(e) / L(e);
    ke = k * [ c(e)^2,      c(e)*s(e), -c(e)^2,     -c(e)*s(e);
               c(e)*s(e),   s(e)^2,    -c(e)*s(e),  -s(e)^2;
              -c(e)^2,     -c(e)*s(e),  c(e)^2,      c(e)*s(e);
              -c(e)*s(e),  -s(e)^2,     c(e)*s(e),   s(e)^2 ];

    dofs = [2*n1-1, 2*n1, 2*n2-1, 2*n2];    % global dofs of this bar
    K(dofs, dofs) = K(dofs, dofs) + ke;

    W = W + Truss.Density * Truss.A(e) * L(e);   % add bar weight
end

% ---- loads ---------------------------------------------------------------
for i = 1:size(Truss.Loads, 1)
    F(Truss.Loads(i, 1)) = F(Truss.Loads(i, 1)) + Truss.Loads(i, 2);
end

% ---- supports: remove fixed dofs and solve K_ff * u_f = F_f -------------
free = setdiff(1:nDof, Truss.Fixed);
u = zeros(nDof, 1);
u(free) = K(free, free) \ F(free);

% ---- member stresses: sigma = (E/L) * [-c -s c s] * u_e ------------------
stress = zeros(1, nElem);
for e = 1:nElem
    n1 = Truss.Elements(e, 1);
    n2 = Truss.Elements(e, 2);
    ue = u([2*n1-1, 2*n1, 2*n2-1, 2*n2]);
    stress(e) = Truss.E / L(e) * [-c(e), -s(e), c(e), s(e)] * ue;
end
end
