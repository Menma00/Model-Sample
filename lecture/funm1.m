function [F,G,H]=funm1(x)
% decision variable x ,y ==> x==>1 y ==>2
% Question 2(ii) in the tutorial question
F(1)=(x(1)-2)^2+(x(2)-3)^2;
F(2)=(x(1)+2)^2+(x(2)+3)^2;
G=0;
H=0;
end