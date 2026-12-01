function [F,G,H]=fun2(x)
% F G H are output
%x - input (vector) 
%x(1)=D x(2)=d

% F- Objective
% F=D^2+2d;
F=(x(1)-3)^2+(x(2)-4)^2+(x(3)-5)^2;

%G - inequality constraint G<0
G=0;

%H - equal constraint  H=0
H=0;
end