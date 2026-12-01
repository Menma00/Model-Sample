function P = penalty_value(F, G, H, wf, wg, wh)
% PENALTY_VALUE  Same penalised objective as lecture/opt_obj.m:
%   P = sum(wf.*F) + sum(wg.*(G+|G|).^2) + sum(wh.*H.^2)
% (G+|G|) is zero when a constraint is met and 2G when it is violated.
P = sum(wf .* F) + sum(wg .* (G + abs(G)).^2) + sum(wh .* H.^2);
end
