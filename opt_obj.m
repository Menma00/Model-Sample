% this function is to calcate the objectvalue from an intial point along a
% moving direct
% xo the initial point
% s moving direction
% t moving step

function [Fobj]=opt_obj(fun,x0,s,t,opt)
    global num_called
	Nx=size(x0);
    if t==0 
    	[F,G,H]=fun(x0);
    else 
        x=x0+s*t;
    	[F,G,H]=fun(x);
    end
    Fobj=0;
    Nf=size(F);
    for i=1:Nf(2)
        Fobj=Fobj+opt.wf(i)*F(i);
    end

    Ng=size(G);
    for i=1:Ng(2)
        t=G(i)+abs(G(i));
        Fobj=Fobj+opt.wg(i)*t*t;
    end
    Nh=size(H);
    for i=1:Nh(2)
        t=H(i);
        Fobj=Fobj+opt.wh(i)*t*t;
    end
    num_called=num_called+1; % record the number of calling objective function

end

