function [x,F] = hj(fun,x0,option)
    global num_called weight
% Hooke-Jeves direct method
% fun the objective function
%x0 the initial point
% eps the accuracy

    N=size(x0);
    Nx=N(2);
    option=opt_init_option(option,fun,x0);
    h=option.alpha*option.accuracy;
    repeat=0;
    x=x0; % x1 the kth solution
    s=x0;
    for i=1:1:Nx
        s(i)=1;
    end
% s does not affect the solution, just use to call opt_fun 
    F=opt_obj(fun,x,s,0,option);
   if option.middle>0
        opt_out_middle(0,x,F,'-');
   end

    ndisp=0;
    eps=option.accuracy;
    while(h>eps)
        if(repeat>10000) 
            break;
        end
        updated=0;
        for i=1:1:Nx
            x(i)=x(i)+h; % move right
            F1=opt_obj(fun,x,s,0,option);
           if F1<F
                F=F1;
                updated=1; % find a better point
            else
                x(i)=x(i)-h; % move back the orginal position
                x(i)=x(i)-h; % move left
                F1=opt_obj(fun,x,s,0,option);
                if F1<F
                    F=F1;
                    updated=1; % find a better point
                else 
                    x(i)=x(i)+h; % move back the orginal position
                end 
            end
        end
        if(updated==0) 
            h=h/2.0;
        end
        repeat=repeat+1;
        ndisp=ndisp+1;
        if option.middle>0
            if(ndisp>option.middle) 
                opt_out_middle(repeat,x,F,'-');
                ndisp=0;
            end
        end

    end
    if option.final
        fprintf('\n\nThe optimal solution is \n');
        opt_out_middle(0,x,F,'*');
    end
end

