function W = truss_weight(A, Truss)
% TRUSS_WEIGHT  Exact truss weight W = density * sum(A_i * L_i)  (lb).
% Weight is linear in the areas, so it needs no surrogate model.
nElem = size(Truss.Elements, 1);
W = 0;
for e = 1:nElem
    n1 = Truss.Elements(e, 1);
    n2 = Truss.Elements(e, 2);
    L = norm(Truss.Nodes(n2, :) - Truss.Nodes(n1, :));
    W = W + Truss.Density * A(e) * L;
end
end
