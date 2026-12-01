function [R2val, RMSEval] = validate_model(model, Aval, Yval)
% VALIDATE_MODEL  Accuracy of fitted models on an independent data set.
% Inputs:  model from fit_models, Aval (n x 10 areas), Yval (n x m FEA values)
% Outputs: R2val   1 x m validation R^2 = 1 - SSE/SST on the new points
%          RMSEval 1 x m validation root mean squared error (same units as Y)
Yhat = predict_model(model, Aval);
m = size(Yval, 2);
R2val = zeros(1, m);
RMSEval = zeros(1, m);
for e = 1:m
    err = Yval(:, e) - Yhat(:, e);
    R2val(e) = 1 - sum(err.^2) / sum((Yval(:, e) - mean(Yval(:, e))).^2);
    RMSEval(e) = sqrt(mean(err.^2));
end
end
