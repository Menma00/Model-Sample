function [x,F] = simplex(fun,x0,option)
% Simplex conjugate method
% fun the objective function
%x0 the initial point
% optiton  parameter settings

%S  a matrix of moving directions 
%s  the current moving direction

%*********************  initilisaing parameter
%nargin is system variable to determine howmany inputs
    alpha=0.5;
    gama=1;
    cigma=0.5;
    ruo=0.25;
    s=x0;

    switch nargin
    case 1
        x0=0;
        option.accuracy=0.01;
    case 2
        option.accuracy=0.01;
    end
    option=opt_init_option(option,fun,x0);
    alpha=option.accuracy*5;
    dim=size(x0);
    Nx=dim(2);

    S=init_vectices(fun,x0,Nx,option);
    x1=x0;
    nLoop=0;
    while nLoop<option.max
        nLoop=nLoop+1;
        x0=calculate_centroid(fun,S,Nx,option);
        [L,U]=order_vectice(S,Nx);
        xl=S(L,:);

        s1=xl(1:Nx)-x0(1:Nx);
        t=norm(s1);
        if(abs(t)<=option.accuracy)
            break;
        end
        x=xl(1:Nx);
        F=xl(Nx+1);
        xu=S(U,:);
        
        % reflection
        xr=x0+alpha*(x0-xu);
        xr(Nx+1)=opt_obj(fun,xr,s,0,option);
        if (xr(Nx+1)>xl(Nx+1)) && (xr(Nx+1)<xu(Nx+1))
          %  disp('reflect')
            S(U,:)=xr;
            continue;
        end
        % expand
        if( xr(Nx+1)<xl(Nx+1)) || (x0(Nx+1)<xl(Nx+1))
            xe=x0+gama*(xr-x0);
            xe(Nx+1)=opt_obj(fun,xe,s,0,option);
            if(xe(Nx+1)<xr(Nx+1))
                S(U,:)=xe;
                x=xe(1:Nx);
                F=xe(Nx+1);
           else
                S(U,:)=xr;
                x=xr(1:Nx);
                F=xr(Nx+1);
            end
            if option.middle
               opt_out_middle(nLoop,x,F,'-');
            end
            continue;
        end
        %contraction
        u2=search_second_large(S,U,Nx);
        x2=S(u2,:);
        if(xr(Nx+1)>=x2(Nx+1))

            xc=x0+ruo*(xu-x0);
            xc(Nx+1)=opt_obj(fun,xc,s,0,option);
            if(xc(Nx+1)<xu(Nx+1))
                S(U,:)=xc;
            else
                S(U,:)=x0;
            end
            continue;
        end
        %shrink

        for i=1:Nx
            if(i~=L)
                y=xl+cigma*(S(i,:)-xl);
                y(Nx+1)=opt_obj(fun,y,s,0,option);
                S(i,:)=y;
            end
            S(Nx+1,i)=10+2*rand(1);
        end
        y=S(Nx+1,:);
        t=opt_obj(fun,y,s,0,option);
        S(Nx+1,Nx+1)=t;
     
    end 
    if option.final
        fprintf('\n\nThe optimal solution is \n');
        opt_out_middle(0,x,F,'*');
    end

end

%initial vectices
function [S]=init_vectices(fun,x0,n,option)
    for i=1:n
        S(i,:)=x0;
        S(i,i)=x0(i)+100*rand(1);
    end
    S(n+1,:)=x0;
    s=x0;
    for i=1:n+1
        x=S(i,:);
        S(i,n+1)=opt_obj(fun,x,s,0,option);
    end
end

% calculate centroid
function [x]=calculate_centroid(fun,S,n,option)
    for j=1:n
        t=0;
        for i=1:n+1
            t=t+S(i,j);
        end
        x(j)=t/(n+1);
    end
    t=opt_obj(fun,x,x,0,option);
   x(n+1)=t;
end

% order vectices
function [l,u]=order_vectice(S,n)
    min=1E30;
    max=-1E30;
    l=-1;
    u=-1;
    for i=1:n+1
        t=S(i,n+1);
        if(t<min)
            min=t;
            l=i;
        end
        if t>max
            max=t;
            u=i;
        end
    end
end
function [u2]=search_second_large(S,U,Nx)
    max=-1E30;
    u2=-1;
    for i=1:Nx+1
        if i==U
            continue;
        end
        t=S(i,Nx+1);
        if t>max
            max=t;
            u2=i;
        end
    end
end
