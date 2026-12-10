%% Unconstrained optimization -- Exercise 1 exam 11/6/2026

clear; close all; clc; 



%% The problem: min f(x(1),x(2))= exp(x(1)) + exp(x(1)-x(2)) 

%% Data

alpha = 0.3;
gamma = 0.7;
tbar = 1;
x0 = [1;1];
tolerance = 10^(-4) ;

%% Method: gradient method with inexact line search


X=[ ];

ITER = 0 ;
x = x0;

[Y,fval,exitflag,output]=fminunc(@f,x0);

while true
    [v, g] = f(x);
    
    X=[X;ITER,x(1),x(2),v,norm(g)];
    
    % stopping criterion
    if norm(g) < tolerance
        break
    end
    
    % search direction
    d = -g;
    
    % Armijo inexact line search
    t = tbar ;
    while f(x+t*d) > v + alpha*g'*d*t
        t = gamma*t ;
    end
        
    % new point
    x = x + t*d ;
    ITER = ITER + 1 ;
    
end
disp('optimal solution')
x
v
norm(g)
ITER

[Y,fval]=fminunc(@f,x0);


function [v, g] = f(x) 

v = exp(x(1))+exp(x(1)-x(2));

g = [exp(x(1))+exp(x(1)-x(2));-exp(x(1)-x(2))];
end