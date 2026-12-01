function [Truss, lim] = truss_config()
% TRUSS_CONFIG  Problem data for the ENM7005B 10 bar truss coursework.
%
% Outputs
%   Truss : struct in the lecture format (see lecture/fea_main.m)
%           Nodes, Elements, Fixed, E, Density, Loads, A
%   lim   : struct of design limits
%           sigma  allowable stress (psi), same in tension and compression
%           disp   allowable nodal displacement (in)
%           Amin   lower bound on each area (in^2)
%           Amax   upper bound on each area (in^2)
%
% The student parameters come from the last four digits of the UB number
% (0047):  A = 1 + 0*0.1 = 1.0,  B = 1 + 0*0.1 = 1.0,  C = 5,  D = 8.
% Only A and B appear in the problem (they scale the loads). C and D are
% not used anywhere in the brief.
% To use a different UB number, change paramA and paramB below.

paramA = 1.0;   % load factor A, P1 = A*1e5 lb
paramB = 1.0;   % load factor B, P2 = B*1e4 lb

P1 = paramA * 1e5;   % downward load at nodes 2 and 4 (lb)
P2 = paramB * 1e4;   % upward load at nodes 1 and 3 (lb)

% Node coordinates (in). Row i holds [x, y] of node i.
Truss.Nodes = [720,360; 720,0; 360,360; 360,0; 0,360; 0,0];

% Bar connectivity. Row e holds [start node, end node] of bar e.
Truss.Elements = [5,3; 3,1; 6,4; 4,2; 3,4; 1,2; 5,4; 6,3; 3,2; 4,1];

% Fixed degrees of freedom. Node i has dofs 2i-1 (x) and 2i (y).
% Nodes 5 and 6 are pinned, so dofs 9, 10, 11 and 12 are fixed.
Truss.Fixed = [9 10 11 12];

% Young's modulus (psi). The brief prints "105 ksi", which is a lost
% superscript: 10^4 ksi = 10^7 psi is the standard value for this truss.
Truss.E = 1e7;

% Material density (lb/in^3)
Truss.Density = 0.1;

% Loads: each row is [global dof, force in lb]. Positive is +x or +y.
Truss.Loads = [4, -P1;     % node 2, y direction, down
               8, -P1;     % node 4, y direction, down
               2,  P2;     % node 1, y direction, up
               6,  P2];    % node 3, y direction, up

% Default areas (in^2); every analysis overwrites Truss.A
Truss.A = ones(1, 10);

% Design limits
lim.sigma = 25000;   % psi, allowable tensile and compressive stress
lim.disp  = 2;       % in, allowable displacement in any direction
lim.Amin  = 0.05;    % in^2
lim.Amax  = 35;      % in^2
end
