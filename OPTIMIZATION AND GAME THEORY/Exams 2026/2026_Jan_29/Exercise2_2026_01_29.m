close all; clear; clc;


%% data 

A=[8  3
    6  2
    7.0  0.5
    2.76 2  
     0.97 8.23
    9.5  0.34
    1.86 4.89
    2.75 6.75
    6.5 1.5];
    
    

B=[ 11  2.4
    5   2
   7.5  3
   5    7
   9  9.6
   8.4  2.54
   9.3  3.45
   6.16 5
   3.5  9];
   


nA = size(A,1);
nB = size(B,1);

% training points
T = [A ; B]; 

%% Linear SVM - dual model (soft margin) - Exercise 5.4

% define the problem
C = 10 ;

y = [ones(nA,1) ; -ones(nB,1)]; % labels
l = length(y);
Q = zeros(l,l);
for i = 1 : l
    for j = 1 : l
        Q(i,j) = y(i)*y(j)*(T(i,:))*T(j,:)' ;
    end
end

% solve the problem
la = quadprog(Q,-ones(l,1),[],[],y',0,zeros(l,1),C*ones(l,1));

% compute vector w
w = zeros(2,1);
for i = 1 : l
   w = w + la(i)*y(i)*T(i,:)'; 
end

% compute scalar b
indpos = find(la > 10^(-3));
ind = find(la(indpos) < C - 10^(-3));
i = indpos(ind(1));
b = 1/y(i) - w'*T(i,:)';

%% plot the solution 

xx = 0:0.1:10;
uuD = (-w(1)/w(2)).*xx - b/w(2);
vvD = (-w(1)/w(2)).*xx + (1-b)/w(2);
vvvD = (-w(1)/w(2)).*xx + (-1-b)/w(2);


plot(A(:,1),A(:,2),'bo',B(:,1),B(:,2),'r*',...
     xx,uuD,'k-',xx,vvD,'b-',xx,vvvD,'r-','Linewidth',1)
axis([0 11 0 11])
title('Optimal separating hyperplane with soft margin')

% Compute the support vectors

supp = find(la > 10^(-3));
suppA = supp(supp <= nA);
suppB = supp(supp > nA);

% Compute the errors xi


for i=1:nA+nB
    if la(i) >0.001 
        xi(i)= 1 - y(i)*(T(i,:)*w +b);
    else xi(i)=0;
    end
end