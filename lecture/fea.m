function [Weight,MaxStress,MaxDisp]=fea(Truss,nShow)
% This program works for almost any 2D truss analysis in finite elements
% analysis
% The Elimination approach is used for this particular method
% Program by Shubham Dhanale
%for this program the inputs are node,conn and isol
% node- Give the co-ordinates of the nodes in the form of a vector 
%       for e.g.[x1 y2;x2 y2;x3 y3;so on...]
% conn- This states the connection of the trusses i.e. the connection of
%       the nodes by the trusses
%       for e.g.[1 2;1 3;2 3;2 4;1 4;3 4;3 6;4 5;4 6;3 5;5 6]
%       The starting node of the 1st element is 1 and the end node is 2
%       according to the problem statement
%       Similarly give the start and end nodes for each element
% isol- This is the inverse of the boundary conditions i.e. the no. of dofs
%       possible. For e.g. according to my problem statement, the node 1 is
%       fixed and node 5 can have movement in only X-direction. So
%       according to the problem 1,2 & 10 = 0. So provide the rest of the
%       nodes
% fixed: fix node component
%******************************************
%Nodes=[0,0;40,0;40,30;0,30];
%Elements=[1,2;2,3;1,3;3,4];
%Fixed=[1 2 4 7 8];
%E=2.95E6;
%Density=11.1;
%Loads=[3,20000;6,-25000];

%****************************************
% caculate isol
% The input from the user ends here
% Following are the sizes of the elemental and force matrix which depend on
% the problem statement. It takes the input from the user and defines the
% matrices
nn=size(Truss.Nodes);

nDim=nn(2);
nNode=nn(1);
if (nDim==0)
    nDim=2;
end


nFixed=size(Truss.Fixed,2);
nFD=nNode-nFixed;
ii=1;
isol=zeros(nDim*nNode,1);
for i=1:nNode
   for (j=1:nDim)
       isol(ii)=ii;
       ii=ii+1;
   end
end
for i=1:nFixed
    t=Truss.Fixed(i);
    nIsol=size(isol,1);
    for j=1:nIsol
        t1=isol(j);
        if(t1==t) 
            isol(j)=[];
            j=j-1;
            nIsol=nIsol-1;
            break;
        end
    end
end

ndof=nDim*nNode;      %Every node has 2 dofs.
nElem=size(Truss.Elements,1);        %this defines the size of elemental matrix
% Here, I have provided the loading conditions according to my problem
% statement
Truss.E=update_data(Truss.E,nElem);
Truss.Density=update_data(Truss.Density,nElem);

% init loads
F=zeros(nDim*nNode,1); 
nLoad=size(Truss.Loads,1);
for i=1:nLoad
   ii=Truss.Loads(i,1);
   F0=Truss.Loads(i,2);
   F(ii)=F0;
end

K=zeros(ndof,ndof);     %Defines size of the global stiffness matrix 
d=zeros(ndof,1);        %Defines size of the displacemetn matrix
% Following loop is the real catch for this type of problems
Weight=0;
for e=1:nElem
    Aera=Truss.A(e);

    n1=Truss.Elements(e,1);      % It defines the first node for the respective element
    n2=Truss.Elements(e,2);      % It defines the second node for the respective element
    
    x1=Truss.Nodes(n1,1);     % X1 co-ordinate of the start node
    y1=Truss.Nodes(n1,2);     % Y1 co-ordinate of the start node
    x2=Truss.Nodes(n2,1);     % X2 co-ordinate of the end node
    y2=Truss.Nodes(n2,2);     % Y2 co-ordinate of the end node
    
    L=sqrt(((x2-x1))^2+((y2-y1)^2)); % Length of the respective truss
    
    l=(x2-x1)/L;    %constant calculated for the truss
    m=(y2-y1)/L;    %constant calculated for the truss
    
    % Now, the values are fed to the elemental matrix according to the
    % standard procedure
    ke=((Aera*Truss.E(e))/L)*[l*l,m*l,-l*l,-m*l;m*l,m*m,-m*l,-m*m;-l*l,-m*l,l*l,m*l;-m*l,-m*m,m*l,m*m];
    
    % Here, we globalize the global matrix according to the respective node
    % and respective displacement
    sctr=[2*n1-1 2*n1 2*n2-1 2*n2];
    K(sctr,sctr)=K(sctr,sctr)+ke;

   Vol=L*Aera*Truss.Density(e);
   Weight=Weight+Vol;
end


% We have got our global matrix. Now we solve the matrices to get the
% displacements at each node
d(isol)=K(isol,isol)\F(isol);
if nShow==1
    fprintf('\n----------Nodal Displacements----------');
    fprintf('\nNo.\tX-Direction\tY-Direction');
    for i=1:nNode
        fprintf('\n%5d  %8.3e   %8.3e',i,d(2*i-1),d(2*i));
    end
end
%Reactions at nodes
f=K*d;
if nShow==1
    fprintf('\n----------Reaction forces----------');
    fprintf('\nNo.\tX-Direction\tY-Direction');
    for i=1:nNode
        fprintf('\n%5d\t%8.3e\t%8.3e',i,f(2*i-1),f(2*i));
    end
end
% Now we print the strains and stresses
if nShow==1
    fprintf('\n----------Elemental strain & stress----------');
    fprintf('\nNo.\tStrain\t\tStress');
end
MaxStress=-1.0E60;
MaxDisp=-1.0E60;

for e=1:nElem
    
    n1=Truss.Elements(e,1);
    n2=Truss.Elements(e,2);
    
    x1=Truss.Nodes(n1,1);
    y1=Truss.Nodes(n1,2);
    x2=Truss.Nodes(n2,1);
    y2=Truss.Nodes(n2,2);
    
    L=sqrt(((x2-x1))^2+((y2-y1)^2));
    l=(x2-x1)/L;    
    m=(y2-y1)/L;
    
    % By following the standars calculations the strains and stresses are
    % calculated
    B=(1/L)*[-l -m l m];
    
    % Again it is calculated by selecting the respective values from the
    % globalized\tstiffness\tmatrix
    sctr=[2*n1-1 2*n1 2*n2-1 2*n2];
    strain=B*d(sctr);
    stress=Truss.E(e)*strain;
    if(abs(stress)>MaxStress)
       MaxStress=abs(stress);
    end
    
    if(abs(strain)>MaxDisp)
       MaxDisp=abs(strain);
    end
    if nShow==1
       fprintf('\n%5d\t%8.3e\t%8.3e',e,strain,stress);
    end
end
end

function [Y]=update_data(X,n)
	nDim=size(X,2);
	Y=zeros(n,1);	
	t=X(1);
	for i=1:n
		if(i<=nDim)
			t=X(i);
		end
		Y(i)=t;
	end
end