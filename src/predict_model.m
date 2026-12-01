function Yhat = predict_model(model, A)
% PREDICT_MODEL  Evaluate the fitted regression models at new designs.
%
% Inputs
%   model : struct from fit_models
%   A     : n x 10 bar areas (in^2), one design per row
% Output
%   Yhat  : n x m predicted responses
%
% For each design the basis row is [1, term_1, ..., term_p], where
% term_j = prod_k x_k^items(j,k); the prediction is basis * beta.

x = area_to_x(A, model.transform);
n = size(x, 1);
p = size(model.items, 1);
basis = ones(n, p + 1);
for i = 1:n
    for j = 1:p
        basis(i, j + 1) = prod(x(i, :) .^ model.items(j, :));
    end
end
Yhat = basis * model.beta;
end
