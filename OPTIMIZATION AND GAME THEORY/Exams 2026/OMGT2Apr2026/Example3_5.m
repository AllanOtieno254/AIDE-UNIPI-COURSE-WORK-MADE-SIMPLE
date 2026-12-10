%% Unconstrained optimization - Newton method - Example 3.5

clear; close all;  

%% data 


x0 = [10;5];
tolerance = 10^(-3) ;

ITER = 0 ;
x = x0 ;
X=[];
while true
    [v, g, H] = f(x);
    X=[X;ITER,x',v,norm(g)];
    % stopping criterion
    if norm(g) < tolerance
        break
    end
    
    % search direction
    d = -inv(H)*g;
    
    
        
    % new point
    x = x + d; 
    ITER = ITER + 1 ;
end

x
v
norm(g)

function [v, g, H] = f(x) 

v = 2*x(1)^4 + 3*x(2)^4 + 2*x(1)^2 + 4*x(2)^2 + x(1)*x(2) - 3*x(1) - 2*x(2)  ;

g = [ 8*x(1)^3 + 4*x(1) + x(2) - 3
      12*x(2)^3 + 8*x(2) + x(1) - 2];

H = [ 24*x(1)^2+4   1
          1        36*x(2)^2+8];

end