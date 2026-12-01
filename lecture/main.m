% num_called is used to record the number of calling problem function.
global num_called
num_called=0;%
opt_reset; % clear number calling
format long
% option is the algorithm settings

    option.accuracy=0.0001;     % algorithm accuracy
    option.middle=1;           % show middle results if (middle>0) or gap to show middle result (HJ)
    option.final=1;             %show the final results
    option.parameter=1;         %show the parameters

    option.alpha=1;             % extra parameter used in power 
    option.qudratic=1;          % qudratic function
    %option.max=100;            % the max number of iterations for newton method
    %weight factors
    option.wf=[100,1];            %  weight factor of objective functions
    %option.wg=[1,1];           %  weight factor of inequal constraints
    %option.wh=[1];              %  weight factor of equal constraints
    option.one=@golden;        % one-dimesion algorithm default is gloden
                                % the possible 1D algorithm: golden newton1 halfinterval
    option.multi=@newton;           % multi-dimensional optimization algorith;
                                %the possible nD algorithm:newton, powell, hj, simplex
    x0=[0,0];                   % dimension of the problem. The dimension of x0 must match the problem.

[Xmin,Fmin]=opt(@funm1,x0,option);


function opt_reset
    global num_called
    clear
    clc
    num_called=0;
end

