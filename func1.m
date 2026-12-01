function [F,G,H]=func1(x)
% decision variable x ,y ==> x==>1 y ==>2
% Question 2(ii) in the tutorial question
F=x(1)^2+6*x(1)*x(2)-4*x(1)-2*x(2);
G(1)=x(1)^2+2*x(2)-1;
G(2)=1-2*x(1)-2*x(2);
H=0;
end