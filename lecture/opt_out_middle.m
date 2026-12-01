function opt_out_middle(ii,x,f,c)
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
   
   fprintf('[%d] \n x=[',num_called);
   Nx=size(x,2);
    for i=1:Nx
        if(i<Nx)
            fprintf('%f,',x(i));
        else 
            fprintf('%f',x(i));
        end
    end
   fprintf('] F=%f\n',f);
    
end