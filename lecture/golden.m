function [x,F] = golden(fun,x0,s,option)
%% fun the objective function f(x)
% x0 the inital point
% s the moving direction
eps=option.accuracy;

	[a,b] = interval(fun,x0,s,option);

	x1=a+0.382*(b-a);
	x2=a+0.618*(b-a);
	F1=opt_obj(fun,x0,s,x1,option);
	F2=opt_obj(fun,x0,s,x2,option);
	while abs(b-a)>eps
        % update [a,b] you can update the following code for differnt 1D
        % algoeirhm
		if F1>F2
			a=x1;
            x1=x2;
            F1=F2;

        	x2=a+0.618*(b-a);
			F2=opt_obj(fun,x0,s,x2,option);
		else
			b=x2;
            x2=x1;
            F2=F1;
			x1=a+0.382*(b-a);
			F1=opt_obj(fun,x0,s,x1,option);
        end
    end
	t=(a+b)/2.0;
	Nx=size(x0);
    for i=1:1:Nx(2)
 		x(i)=x0(i)+s(i)*t;
    end
	F=opt_obj(fun,x,s,0,option);


end