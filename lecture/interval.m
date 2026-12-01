function [a,b] = interval(fun,x0,s,option)
    eps=option.accuracy;
    delta=5*eps;
	a=-delta;
	b=delta;
	t=0;
	fa=opt_obj(fun,x0,s,a,option);
	fb=opt_obj(fun,x0,s,b,option);
	f0=opt_obj(fun,x0,s,t,option);
	while (f0>fa) || (f0>fb)
    	delta=2*delta;
		if fa>fb
			fa=f0;a=t;
			f0=fb;t=b;
			b=t+delta;
			fb=opt_obj(fun,x0,s,b,option);
        else
			b=t;fb=f0;
			t=a;f0=fa;
			a=t-delta;
			fa=opt_obj(fun,x0,s,a,option);
        end
    end
end

