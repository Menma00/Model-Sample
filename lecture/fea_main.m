clear all

AL=[1,1,1,1,1];
AU=[11,11,11,11,11];
A0=[1,1,1,1,1];
nStep=4;

% Truss structure  
Truss.Nodes=[0,0;40,0;40,30;0,30]; % Node coordinate
Truss.Elements=[1,2;2,3;1,3;3,4]; %Element or connections
Truss.Fixed=[1 2 4 7 8];     % boundary
Truss.E=2.95E6;      % stiffness
Truss.Density=11.1;  % density
Truss.A=A0;
Truss.Loads=[3,20000;6,-25000];  % Loads

% test finite element analysis
%[W,S,D]=fea(Truss,1)
%Loads=[3,20000;6,-25000];

% generate inputs and run FEA

[X,Y]=fea_even(AL,AU,nStep,Truss,1);
%[X,Y]=fea_rand(AL,AU,10,Truss,1);
%[W,S,D]=fea(Truss,1)

% data regression
% settings
option.decimal=8;     % the demails for factors
option.predicted=1;   %show predicted value
option.statistics=1;  % show statistics
option.all=0;  % show all the items
order=2;

%run data regression
%myfit(X,Y,order,option);
