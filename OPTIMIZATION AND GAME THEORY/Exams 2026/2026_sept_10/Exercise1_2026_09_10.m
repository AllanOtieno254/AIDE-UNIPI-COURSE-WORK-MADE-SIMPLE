
%% Exercise 1 - Sept, 10, 2026 - Log barrier

clear; close all; clc;

%% data 

global  A b eps;

%Q = [ 2 -1 0 ;-1 2 1; 0 1 2 ] ;
%c = [ -3 ; -4; -5 ] ;
A = [1 1 1;-1 0 0; 0 -1 0 ;0 0 -1 ];
b = [ 12; -2 ; 0; -1  ];


delta = 1e-3 ;
tau = 0.5 ;
eps0 = 1 ;
x0 = [3;1;2];

%% barrier method


x = x0;
eps = eps0 ;
m = size(A,1) ;

SOL=[]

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

fprintf('\t eps \t x(1) \t x(2) \t x(3) \t gap \t  pval \n\n');
SOL
fun=@(x) x(1)*log(x(1))+x(2)^2+x(3)^2-3*x(1)-x(2)-x(3);
[XQ,VALQ,exitflag,output,lambda]=fmincon(fun,x0,A,b)
%% logarithmic barrier function

function v = logbar(x)

    global  A b eps

    v = x(1)*log(x(1))+x(2)^2+x(3)^2-3*x(1)-x(2)-x(3)  ;
    
    for i = 1 : length(b)
        v = v - eps*log(b(i)-A(i,:)*x) ;
    end

end