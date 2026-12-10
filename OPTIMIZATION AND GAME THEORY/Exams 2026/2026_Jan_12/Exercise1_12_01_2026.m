
%% Exercise 1 - Jan, 12, 2026 - Log barrier

clear; close all; clc;

%% data 

global  A b eps;

A = [-2 0;0 -1 ];
b = [1; 1];

delta = 1e-4 ;
tau = 0.5 ;
eps1 = 1 ;
x0 = [3;5];

%% barrier method


x = x0;
eps = eps1 ;
m = size(A,1) ;

SOL=[];

while true
    [x,pval] = fminunc(@logbar,x);
    gap = m*eps;
    SOL=[SOL;eps,x',gap,pval];
    if gap < delta
        break
    else
        eps = eps*tau;
    end
end

fprintf('\t eps \t x(1) \t x(2) \t gap \t  pval \n\n');
SOL

fun= @(x) (x(1)+x(2))*exp(x(1)+x(2));

[XQ,VALQ,exitflag,output,lambda]=fmincon(fun,x0,A,b)

%% logarithmic barrier function

function v = logbar(x)

    global A b eps

    v = (x(1)+x(2))*exp(x(1)+x(2));
    
    for i = 1 : length(b)
        v = v - eps*log(b(i)-A(i,:)*x) ;
    end

end