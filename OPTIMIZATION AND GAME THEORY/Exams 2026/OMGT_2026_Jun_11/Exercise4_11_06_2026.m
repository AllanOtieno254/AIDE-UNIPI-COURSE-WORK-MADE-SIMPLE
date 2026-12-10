%% Exercise 4 - matrix game - mixed strategies Nash equilibrium

clear all

C=[1,0,2,1; 4,1,2,2;1 -1 1 1]


m = size(C,1);
n = size(C,2);
c=[zeros(m,1);1];
A= [C', -ones(n,1)]; b=zeros(n,1); Aeq=[ones(1,m),0]; beq=1;
lb= [zeros(m,1);-inf]; 
%lb=[0;0;0.4;-inf];     % Soluzione alternativa
options=optimoptions('linprog','Algorithm','interior-point')
ub=[];
%ub=[1;0.75 ;0.25 ;inf];
[sol,Val,exitflag,output,lambda] = linprog(c, A,b, Aeq, beq, lb, ub,options);
x = sol(1:m)
y = lambda.ineqlin

% Solve the dual problem associated with Pl. 2
c1=[zeros(n,1);-1];
A1=[-C,ones(m,1)];
b1=zeros(m,1);
A1eq=[ones(1,n),0];
b1eq=1;
lb1=[zeros(n,1);-Inf];
ub1=[ones(n,1);Inf]
ub1(1)=0.25;  % Soluzione alternativa
[sold,Vald,exitflag,output,lambdadual]=linprog(c1,A1,b1,A1eq,b1eq,lb1,ub1)