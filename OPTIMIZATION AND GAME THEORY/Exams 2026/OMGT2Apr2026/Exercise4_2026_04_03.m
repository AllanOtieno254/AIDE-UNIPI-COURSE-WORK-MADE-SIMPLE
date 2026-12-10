%% Exercise 4 - matrix game - mixed strategies Nash equilibrium

clear all

C=[-1,2, 1,2; 0 3 3 1;1 1 2 0]


m = size(C,1);
n = size(C,2);
c=[zeros(m,1);1];
A= [C', -ones(n,1)]; b=zeros(n,1); Aeq=[ones(1,m),0]; beq=1;
lb= [zeros(m,1);-inf]; 
%lb=[0;0;0;0;-inf];     % Soluzione alternativa
ub=[];
%ub=[1;0.9 ; 1 ;inf];
[sol,Val,exitflag,output,lambda] = linprog(c, A,b, Aeq, beq, lb, ub);
x = sol(1:m)
y = lambda.ineqlin
