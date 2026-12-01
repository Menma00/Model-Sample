function Y = collect_data(A, Truss)
% COLLECT_DATA  Run the FEA at every design in A and store the responses.
%
% Inputs
%   A     : n x 10 matrix of bar areas (in^2), one design per row
%   Truss : truss struct from truss_config
% Output
%   Y     : n x 19 matrix, one row per design:
%           columns 1-10  bar stresses sigma_1..sigma_10 (psi, + tension)
%           columns 11-18 free nodal displacements u_1..u_8 (in)
%                         (dofs 1-8 = x and y of nodes 1 to 4)
%           column  19    weight W (lb)

n = size(A, 1);
Y = zeros(n, 19);
for i = 1:n
    Truss.A = A(i, :);
    [W, stress, u] = fea_full(Truss);
    Y(i, 1:10)  = stress;
    Y(i, 11:18) = u(1:8)';
    Y(i, 19)    = W;
end
end
