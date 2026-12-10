%% Constrained optimization -Exercise 1, exam 2026/4/02  - Penalty method

clear; close all; clc;

 

global  A b eps;

%% data


A = [2 3 ; -2 -1 ;0 -1  ];
b = [ 6 ; -2 ; 0 ];

tau = 0.2 ;
eps0 = 5 ;
tolerance = 10^(-6) ;




eps = eps0;
x = [1;1];
iter = 1;
SOL=[];

while true
    [x,pval] = fminunc(@p_eps,x);      
    infeas = max(A*x-b);
    
    SOL=[SOL;iter,eps,x',infeas,pval];
    if infeas < tolerance
        break
    else
        eps = tau*eps;
        iter = iter + 1 ;
    end
end



fprintf('\t iter \t eps \t x(1) \t x(2) \t max(Ax-b) \t pval \n');

SOL

[XX,FFval,exitflag,output,lambda]=fmincon(@(x)x(1)^2 +x(2)^2 -log(2*x(1)+x(2)),[1;1],A,b) 
%% penalized function

function v= p_eps(x) 

    global  A b eps;

    v = x(1)^2 +x(2)^2 -log(2*x(1)+x(2)) ;
  

    for i = 1 : size(A,1)
        v = v + (1/eps)*(max(0,A(i,:)*x-b(i)))^2 ;
    end

end