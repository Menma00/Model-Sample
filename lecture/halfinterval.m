function [x,F] = halfinterval(fun,x0,s,option)
%% fun the objective function f(x)
% x0 the inital point
% s the moving direction

    eps=option.accuracy;

	[a,b] = interval(fun,x0,s,option);

	Fa=opt_obj(fun,x0,s,a,option);
	Fb=opt_obj(fun,x0,s,b,option);
	while abs(b-a)>eps
        % update [a,b] you can update the following code for differnt 1D
        % algoeirhm
        t=(a+b)/2.0;
    	F0=opt_obj(fun,x0,s,t,option);
 
		if Fa>Fb
			a=t;
            Fa=F0;
		else
			b=t;
            Fb=F0;
        end
    end
	t=(a+b)/2.0;

	Nx=size(x0);
    for i=1:1:Nx(2)
 		x(i)=x0(i)+s(i)*t;
    end
	F=opt_obj(fun,x,s,0,option);


end