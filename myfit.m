
function myfit(x,y,order,option)

option=fit_init_option(option);

% Developed by Jian-Ping Li for Modelling and Optimisation
    Nx=size(x,2);
    Nd=size(x,1);
    Ny=size(y,2);
    Ndy=size(y,1);
    if(Nd~=Ndy)
        fprintf(2,'\nThe row number of x does not equalt to the row number of y\n');
        return;
    end
    if(Nd<=0)
        fprintf(2,'\nNo data is provided!\n');
        return;
    end
    if(order<=0)
        order=1;
    end
    % Initalise the order for each output
    Yp=zeros(size(y));
    if(option.statistics<=0)
        fprintf('\nRegression models are\n');
    end
    for (e=1:Ny)
        myOrder=get_data(order,e); % get output order
        % generate items
        myItems=fit_items(Nx,myOrder);
        nItem=size(myItems,1);
        Y=y(:,e);
        XX=zeros(Nd,nItem+1);
        XX(:,1)=1;
        for i=1:Nd
           for j=1:nItem
               t=1;
               for k=1:Nx
                   d=myItems(j,k);
                   if d>0
                       t1=x(i,k);
                       if(d>1)
                           t1=t1^d;
                       end
                       t=t*t1;
                   end
               end
               XX(i,j+1)=t;
           end
        end
        beta=XX\Y;
 %       Z=inv(XX'*XX);; % this is for SE may not correct

        myFun=num2str(beta(1),option.decimal);
        for(i=1:nItem)
            t=beta(i+1);
            if(abs(t)<=option.min)
                continue;
            end
            s='';
            if (t>0)
                s=sprintf('+%s*',num2str(t,option.decimal));
            else
                s=sprintf('%s*',num2str(t,option.decimal));
            end
            s1=fit_format_item(myItems(i,:),Nx);

            myFun=append(myFun,s,s1);
        end
        strCom=sprintf('y%d=@(x)(%s);',e,myFun);
        eval(strCom);
        SSE=0;
        nSum=0;
        nSum0=0;
        for i=1:Nd
            x0=x(i,:);
            strCom=sprintf('t=y%d(x0);',e);
            eval(strCom);
            Yp(i,e)=t;

            SSE=SSE+(y(i,e)-t)^2;
            nSum=nSum+t;
            nSum0=nSum0+y(i,e);
        end
        if(option.statistics>=1)
           yBar=nSum0/Nd;
           yPBar=nSum/Nd;
            SSR=0;
            SST=0;
             for i=1:Nd
                SSR=SSR+(Yp(i,e)-yPBar)^2;
                SST=SST+(y(i,e)-yBar)^2;
            end
            Rsquare=1.0-SSE/(SST);
            Radjust=1.0-(Nd-1)*SSE/((Nd-nItem)*(SST));
             fprintf('\n\n**********Regression for y(%d) **********\n',e);
             fprintf('\nRegression model is\n');
            fprintf('\ny(%d)=%s;',e,myFun);
            fprintf('\n\nEstimated Coefficients');
            fprintf('\n\t\t\tEstimate');
            %fprintf('\tSE\t\ttStat\t\tpValue')
            fprintf('\n\t\t\t________');
            %fprintf('\t________\t_________\t_________')
            for i=1:size(beta,1)
                t=beta(i);
                if(option.all<=0)
                    if(abs(t)<=option.min)
                        continue;
                    end
                end
                if(i==1)
                    fprintf('\n\t(Intercept)')
                else
                   strCom=fit_format_item(myItems(i-1,:),Nx);
                   if(strlength(strCom)<7)
                        fprintf('\n\t%s\t',strCom);
                   else
                        fprintf('\n\t%s',strCom);
                   end
                end
                fprintf('\t%f',beta(i));
     %           fprintf('\t%f',sqrt(Z(i,i)));
                
            end
            fprintf('\n\nNumber of observation: %d, Error degress of freedom: %d',Nd,Nd-nItem);
            fprintf('\nRoot Mean Squared Error: %f',SSE);
            fprintf('\nR-sqaured: %f  Adjusted R-sqaured:  %f',Rsquare,Radjust);
        else
            fprintf('\ny(%d)=%s;',e,myFun);
       end    
    end   
    if(option.predicted>=1)
        fprintf('\n\n=============Predicted values and related errors=====================\n');
        errors=Yp-y;
        results=table(y,Yp,errors)
    end

    fprintf('\n');
end
function [item]=fit_format_item(A,Nx)
    item=' ';
    for j=1:Nx
        d=A(j);
        if(d==0)
            continue;
        end
        if(d>1)
            s1=sprintf('x(%d)^%d',j,d);
        else
            s1=sprintf('x(%d)',j);
        end
        if(item==' ')
            item=s1;
        else 
            item=append(item,'*',s1);
        end
    end
end
function [items]=fit_items(nx,no)
    % generate orders(no)
    items=zeros(nx*no,nx);
    k=1;
    A=zeros(1,nx);
    for (e=1:no)
        v=3;
        
        A(:,:)=0;
        A(1)=e;
        MaxOrder=e;
        while 1
            while 1
%                show_data(k,A);
                items(k,:)=A;
                k=k+1;
                A(2)=A(2)+1;
                A(1)=A(1)-1;
                if(A(1)<0)
                    break;
                end
            end

            if(A(v)<MaxOrder)
                A(v)=A(v)+1;
                MaxOrder=e;
                for i=v:nx
                    MaxOrder=MaxOrder-A(i);
                end
              
                A(1:v-1)=0;
                A(1)=MaxOrder;
                if(MaxOrder>=0)
                    continue;
                end
            end
            MaxOrder=0;
           for i=v:nx
                MaxOrder=MaxOrder+A(i);
           end
            while 1
                if(v>nx)
                    break;
                end
                if(MaxOrder<e)
                    A(v)=A(v)+1;
                    break;
                end
                MaxOrder=MaxOrder-A(v);
                v=v+1;
          end
             if(v>nx)
                    break;
              end
                
            MaxOrder=e;
            for i=v:nx
                  MaxOrder=MaxOrder-A(i);
            end
              
            A(1:v-1)=0;
            A(1)=MaxOrder;
            if(MaxOrder<0)
                break;
            end
            v=3;
        end
    end
end
function [y]=get_data(x,i)
	row=size(x,2);
	col=size(x,1);
    total=row*col;
    if(i>total)
        y=x(1);
        return;
    end
    y=x(i);
end
function show_data(k,x)
	nDim=size(x,2);
    fprintf('\n[%i] ',k);
 		    for j=1:nDim
                fprintf('  %f  ',x(j));
            end
end

function [y]=fit_init_option(opt)
    % algorithm accuracy
    y=opt;
    if isfield(y,'decimal')==0
        y.decimal=5;
    end
    if isfield(y,'predicted')==0
        y.predicted=1;
    end
    if isfield(y,'min')==0
        y.min=0;
    end
    if isfield(y,'all')==0
        y.all=0;
    end
    if(y.min<0) 
        y.min=0;
    end
    if isfield(y,'statistics')==0
        y.statistics=1;
    end
    
end