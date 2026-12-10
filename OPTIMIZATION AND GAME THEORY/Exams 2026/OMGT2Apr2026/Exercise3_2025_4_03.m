%% Exercise 3 - Multiobjective optimization

clear all;

Q1 = [2 0; 0 0];
Q2 = [0 1; 1 2] ;
c1=[0 -2]';
c2=[0 0]';

A =[0 1];
b = 1;

% solve the scalarized problem with  alfa1 in [0,1] 

MINIMA=[ ]; % First column: value of alfa1 

LAMBDA=[ ]; % First column: value of alfa1
EIGV=[];
for alfa1 = 0 : 0.01 : 1 
   [L,V]=  eig(alfa1*Q1+(1-alfa1)*Q2)   
EIGV=[EIGV;alfa1,diag(V)',L(:,1)',L(:,2)']; 
 
   %[x,fval,exitflag,output,lambda] = quadprog(alfa1*Q1+(1-alfa1)*Q2,alfa1*c1+(1-alfa1)*c2,A,b) ; 
   H=alfa1*Q1+(1-alfa1)*Q2;
   c=alfa1*c1+(1-alfa1)*c2;
[x,fval,exitflag,output,lambda] = fmincon(@(x) 0.5*x'*H*x+c'*x,[0;0],A,b)
MINIMA=[MINIMA; alfa1 x'];
LAMBDA=[LAMBDA;alfa1,lambda.ineqlin'];
end

  plot(MINIMA(:,2),MINIMA(:,3), 'r*')