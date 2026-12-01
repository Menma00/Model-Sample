function [x,F] = gradient(fun,x0,option)
% Steppest decent method (Gradient)
% fun the objective function
% g the grident function
%x0 the initial point
% eps the accuracy
%*********************  initilisaing parameter
switch nargin
case 1
    x0=0;
    option.accuracy=0.01;
case 2
    option.accuracy=0.01;
    
end
option=opt_init_option(option,fun,x0);
opt1=option.one;
eps=option.accuracy;

    nloop=0;
     x=x0;
    ds=eps+1;

	while ds>eps	
        s=getGradient(fun,x,option,0);
        x1=x;
		[x,F]=opt1(fun,x1,s,option);
        y=x-x1;
        ds=norm(s);
	    nloop=nloop+1;
        if nloop>option.max
            break;
        end
     if option.middle
           out_middle(nloop,x,F,'=');
     end
        x1=x;
   end
    if option.final
           out_middle(0,x,F,'*');
    end

end



function [y]=init_option(opt)
    y=opt;
    % algorithm accuracy
    if isfield(y,'accuracy')==0
        y.accuracy=0.0001;
    end
    %  one dimention algorithm
    disp(isfield(y,'one'))
    if isfield(y,'one')==0
        y.one=@golden;
    end
    %  if the middle result is shown
    if isfield(y,'middle')==0  
        y.middle=0;
    end
    if isfield(y,'max')==0  
        y.max=100;
    end
    if isfield(y,'final')==0  
        y.final=1;
    end
end

function out_middle(ii,x,f,c)
    global num_called
   for i=1:15
       fprintf('%c',c);
   end
   if ii>0
       fprintf ('  %d  ',ii);
   end
   for i=1:15
       fprintf('%c',c);
   end
   
   fprintf('%d \nx=[',num_called);
   ndim=size(x);
    for i=1:ndim(2)
        fprintf('%f,',x(i));
    end
   fprintf('] F=%f\n',f);
    
end