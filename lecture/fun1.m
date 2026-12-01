function [F,G,H]=fun1(x)
% objective function
F=x(1)^2-4*x(1)+5;
%inequality constraint
G=0; % x>=2
% equal constraint
H=0;
end
