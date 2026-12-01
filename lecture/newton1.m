function [x,F] = newton1(fun,x0,s,option)
%% fun the objective function f(x)
% g1 - first derivertive function
% g2 - second derivetive function
% x0 the inital point
% eps accuracy
	k=0;
    eps=option.accuracy;

	x=x0;
	t=eps+1;
    h=5*eps;

    nloop=0;
	while abs(t)>eps
        F1=opt_obj(fun,x,s,-h,option);
        F0=opt_obj(fun,x,s,0,option);
        F2=opt_obj(fun,x,s,h,option);
        g1=(F2-F0)/h;
        g2=(F1+F2-2*F0)/(h*h);
		t=-g1/g2;
		x=x+t*s;
        nloop=nloop+1;
        if(nloop>option.max) 
            break;
        end
	end
    F=opt_obj(fun,x,s,0,option);
end