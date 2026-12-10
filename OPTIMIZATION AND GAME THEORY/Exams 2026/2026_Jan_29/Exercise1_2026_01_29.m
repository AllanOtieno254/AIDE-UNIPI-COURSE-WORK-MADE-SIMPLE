clear; close all; 


%% Problema definition

 
Q=[4 1 0 1;1 2 0  0 ;0 0 4 2;1 0 2 2]

c = [-2 9 6 4]';

disp('eigenvalues of  Q:')
eig(Q)

%% Parameters


Tolerance = 10^(-3);

%% Gradient method with exact line search


% starting point
 x = [1 -2 1 1]';


X=[ ];

for ITER=1:1000
    v = 0.5*x'*Q*x + c'*x;
    g = Q*x + c ;
    X=[X;ITER,x',v,norm(g)];

    % stopping criterion
    if norm(g) < Tolerance
        break
    end
    
    %   search direction
    d = -g;
    
    %   exact line search
    t = norm(g)^2/(d'*Q*d) ;
        
    %   new point
    x = x + t*d ;
end
disp('optimal solution')
x
disp('optimal value')
v
disp('gradient norm at the solution')
norm(g)
disp('number of iterations')
ITER



