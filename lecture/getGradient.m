function [g,H]=getGradient(fun,x0,option,ishessen)
    n=size(x0);
    h=option.accuracy*5;
    if (h<=0)
        h=0.01;
    end
    if ishessen==0
        H=0;
    end

        s=zeros(n);
        F0=opt_obj(fun,x0,s,0,option);
       
    for i=1:n(2)
        x0(i)=x0(i)+h;
        F1=opt_obj(fun,x0,s,0,option);
       
        g(i)=(F1-F0)/h;
        x0(i)=x0(i)-h;
        if ishessen==1
            for j=1:n(2)
                x0(j)=x0(j)+h;
                F2=opt_obj(fun,x0,s,0,option);
                x0(i)=x0(i)+h;
                F3=opt_obj(fun,x0,s,0,option);

                x0(i)=x0(i)-h;
                x0(j)=x0(j)-h;

                H(i,j)=(F3+F0-F1-F2)/(h*h);
                
            end
        end
    end

end