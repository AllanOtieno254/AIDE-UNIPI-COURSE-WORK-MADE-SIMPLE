%% Unconstrained optimization -- Exercise 1 exam 22/07/2026

clear; close all; clc; 

global Q c

%% The problem: min f(x(1),x(2),x(3))= x(1)^2 + 4x(2)^2 +x(3)^2 - 4x(1)*x(2)-2x(1)*x(3) +4x(2)*x(3) -x(1)+x(2) +x(3)

%% Data
Q=[2 4 1;4 8 2; 1 2 4]

c=[-1 -2 1]';

eig(Q)

alpha = 0.4;
gamma = 0.9;
tbar = 1;
x0 = [0;2;4];
tolerance = 10^(-4) ;

%% Method: gradient method with inexact line search


X=[ ];

ITER = 0 ;
x = x0;

while true
    [v, g] = f(x);
    
    X=[X;ITER,x(1),x(2),x(3),v,norm(g)];
    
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

[Y,fval]=fminunc(@f,x0)


function [v, g] = f(x) 

global Q c
v = 0.5*x'*Q*x +c'*x;

g = Q*x+c;
end