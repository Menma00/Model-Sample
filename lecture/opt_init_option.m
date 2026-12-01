function [y]=opt_init_option(opt,fun,x0)
    % algorithm accuracy
    y=opt;
    if isfield(y,'init')==0
        y.init=1;
    end
    if(y.init==0)
        return ;
    end
    if isfield(y,'accuracy')==0
        y.accuracy=0.0001;
    end
    %  one dimention algorithm
    if isfield(y,'one')==0
        y.one=@golden;
    end
    %  n dimention algorithm
    if isfield(y,'multi')==0
        y.multi=@powell;
    end
    %  only 1D is runing for testing 1D algorithm
   
    if isfield(y,'oneonly')==0
        y.oneonly=0;
    end
    % extra parameter
    if isfield(y,'alpha')==0
        y.alpha=1;
    end
    
    %  if the middle result is shown
    if isfield(y,'middle')==0  
        y.middle=0;
    end
    %  qudratic function
    if isfield(y,'qudratic')==0  
        y.qudratic=0;
    end
    if isfield(y,'max')==0  
        y.max=100;
    end
    if isfield(y,'final')==0  
        y.final=1;
    end
    if isfield(y,'final')==0  
        y.final=1;
    end
     if isfield(y,'wf')==0  
        y.wf=1;
    end
     if isfield(y,'wg')==0  
        y.wg=1;
     end
     
     if isfield(y,'wh')==0  
        y.wh=1;
    end
    [F,G,H]=fun(x0);
% weight factor for objective
    Nx=size(F);
    y.wf=opt_weight(y.wf,Nx(2));
% weight factor for g(x)

    Ng=size(G);
    y.wg=opt_weight(y.wg,Ng(2));
% weight factor for h(x)
    Nh=size(H);
    y.wh=opt_weight(y.wh,Nh(2));
    y.called=0;
    
end

function [w]=opt_weight(x,n)
    t=x(1);
    w=x;
    Nx=size(x);
    y=Nx(2);
    while(y<n)
        y=y+1;
        w(y)=t;
    end
end