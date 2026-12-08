function model = fit_models(Atrain, Ytrain, order, transform)
% FIT_MODELS  Fit one polynomial regression model per output column using
% the lecture regression (through myfit_fixed) and return everything
% needed to evaluate the models later in code.
%
% Inputs
%   Atrain    : n x 10 bar areas of the training designs (in^2)
%   Ytrain    : n x m responses to fit (e.g. 10 stresses and 8 displacements)
%   order     : polynomial order (1 = linear, 2 = full quadratic)
%   transform : 'recip' to regress on x = 1./A (reciprocal areas)
%               'area'  to regress on x = A directly
% Output
%   model : struct with fields
%           beta      (p+1) x m coefficients
%           items     p x 10 exponents of each term
%           order, transform
%           R2, R2adj, RMSE   1 x m training statistics

x = area_to_x(Atrain, transform);
option.print = 0;                     % keep the command window readable
[beta, items, Yp, stats] = myfit_fixed(x, Ytrain, order, option);

model.beta = beta;
model.items = items;
model.order = order;
model.transform = transform;
model.R2 = stats.R2;
model.R2adj = stats.R2adj;
model.RMSE = stats.RMSE;
end
